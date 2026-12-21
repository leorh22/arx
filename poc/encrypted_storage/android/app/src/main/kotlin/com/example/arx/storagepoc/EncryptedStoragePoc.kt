package com.example.arx.storagepoc

import android.content.Context
import android.database.sqlite.SQLiteDatabase as PlainDatabase
import android.database.sqlite.SQLiteDatabaseCorruptException
import android.database.sqlite.SQLiteException
import android.os.SystemClock
import android.system.Os
import net.zetetic.database.DatabaseErrorHandler
import net.zetetic.database.Logger
import net.zetetic.database.NoopTarget
import net.zetetic.database.sqlcipher.SQLiteConnection
import net.zetetic.database.sqlcipher.SQLiteDatabase
import net.zetetic.database.sqlcipher.SQLiteDatabaseHook
import net.zetetic.database.sqlcipher.SQLiteNotADatabaseException
import java.io.DataInputStream
import java.io.File
import java.security.MessageDigest
import java.security.SecureRandom

internal class EncryptedStoragePoc(private val context: Context) {
    private val directory get() = File(context.noBackupFilesDir.canonicalFile, "storage_poc")
    private val preserveDatabase = DatabaseErrorHandler { _, error -> throw error }

    fun runTests(): Map<String, Any?> {
        val startedAt = SystemClock.elapsedRealtime()
        val results = mutableListOf<TestResult>()
        val key = ByteArray(32)
        val wrongKey = ByteArray(32)
        var database: SQLiteDatabase? = null
        var identity: EngineIdentity? = null
        var failure = false
        var stepIndex = 0

        fun step(block: () -> Unit) {
            val name = TEST_NAMES[stepIndex++]
            val start = SystemClock.elapsedRealtime()
            try {
                block()
                results.add(TestResult(name, "PASS", SystemClock.elapsedRealtime() - start))
            } catch (error: Exception) {
                results.add(TestResult(name, "FAIL", SystemClock.elapsedRealtime() - start, safeError(error)))
                throw error
            } catch (error: LinkageError) {
                results.add(TestResult(name, "FAIL", SystemClock.elapsedRealtime() - start, "Native library unavailable."))
                throw error
            }
        }

        try {
            step {
                clearArtifacts()
                val random = SecureRandom()
                random.nextBytes(key)
                random.nextBytes(wrongKey)
                requireCheck(!key.contentEquals(wrongKey), "Random keys unexpectedly matched.")
                System.loadLibrary("sqlcipher")
                Logger.setTarget(NoopTarget())
                requireCheck(SQLiteDatabase.hasCodec(), "SQLCipher codec unavailable.")
            }

            step {
                // Establish the engine identity on a keyed, empty probe before inserting records.
                requireCheck(directory.mkdir(), "Cannot create the experimental directory.")
                openVerified(File(directory, "engine-probe.db"), key, create = true).use { probe ->
                    identity = EngineIdentity(
                        scalar(probe, "PRAGMA cipher_version"),
                        scalar(probe, "SELECT sqlite_version()"),
                        scalar(probe, "PRAGMA cipher_provider"),
                        scalar(probe, "PRAGMA cipher_provider_version"),
                    )
                }
            }

            val file = File(directory, "records.db")
            step {
                database = openVerified(file, key, create = true)
                database!!.execSQL("CREATE TABLE records (id INTEGER PRIMARY KEY, label TEXT NOT NULL, note TEXT NOT NULL)")
            }
            step {
                val db = database!!
                db.beginTransaction()
                try {
                    db.compileStatement("INSERT INTO records (id, label, note) VALUES (?, ?, ?)").use { statement ->
                        RECORDS.forEachIndexed { index, record ->
                            statement.bindLong(1, (index + 1).toLong())
                            statement.bindString(2, record.first)
                            statement.bindString(3, record.second)
                            statement.executeInsert()
                        }
                    }
                    db.setTransactionSuccessful()
                } finally {
                    db.endTransaction()
                }
            }
            step {
                val db = database!!
                db.close()
                database = null
                requireCheck(!db.isOpen, "Database remained open.")
                requireCheck(file.isFile && file.length() > 16, "Encrypted database file is missing or empty.")
                val header = ByteArray(16)
                DataInputStream(file.inputStream()).use { input ->
                    input.readFully(header)
                }
                requireCheck(!header.contentEquals("SQLite format 3\u0000".toByteArray(Charsets.US_ASCII)),
                    "Unexpected plaintext SQLite header.")
            }
            step {
                database = openVerified(file, key, create = false)
            }
            step {
                val db = database!!
                verifyRecords(db)
                db.close()
                database = null
            }

            var before: FileSnapshot? = null
            step {
                before = snapshot(file)
                try {
                    openVerified(file, wrongKey, create = false).use { db -> verifyRecords(db) }
                    throw CheckFailure("Incorrect key was accepted.")
                } catch (_: SQLiteNotADatabaseException) {
                    // SQLCipher reports SQLITE_NOTADB for an invalid key on this format.
                } catch (_: SQLiteDatabaseCorruptException) {
                    // A corruption rejection is also valid if the correct key can still read the file.
                }
            }
            step {
                requireCheck(snapshot(file) == before, "Database identity or bytes changed after the incorrect key.")
                openVerified(file, key, create = false).use { db -> verifyRecords(db) }
                requireCheck(snapshot(file) == before, "Database changed during verification.")
            }
            step {
                val copy = File(directory, "plain-copy.db")
                file.copyTo(copy)
                requireCheck(snapshot(copy).sha256 == snapshot(file).sha256, "Experimental copy does not match the original.")
                // Positive control confirms the unencrypted Android engine can perform a valid query.
                PlainDatabase.create(null).use { db ->
                    db.rawQuery("SELECT 1", null).use { cursor ->
                        requireCheck(cursor.moveToFirst() && cursor.getInt(0) == 1, "Ordinary SQLite control failed.")
                    }
                    db.rawQuery("PRAGMA cipher_version", null).use { cursor ->
                        requireCheck(!cursor.moveToFirst(), "Ordinary SQLite control unexpectedly supports SQLCipher.")
                    }
                }
                try {
                    PlainDatabase.openDatabase(copy.absolutePath, null, PlainDatabase.OPEN_READONLY) { _ ->
                        // Preserve the experimental copy if the framework reports corruption.
                    }.use { db ->
                        db.rawQuery("SELECT count(*) FROM sqlite_master", null).use { cursor ->
                            requireCheck(cursor.moveToFirst(), "Ordinary SQLite returned an unexpected empty result.")
                        }
                    }
                    throw CheckFailure("Ordinary SQLite accepted the encrypted database.")
                } catch (_: SQLiteDatabaseCorruptException) {
                    // SQLite reports an unreadable database when given the encrypted copy.
                }
            }
        } catch (_: Exception) {
            failure = true
        } catch (_: LinkageError) {
            failure = true
        } finally {
            while (stepIndex < TEST_NAMES.lastIndex) {
                results.add(TestResult(TEST_NAMES[stepIndex++], "SKIPPED", 0, "A preceding test failed."))
            }
            try {
                step {
                    try {
                        database?.close()
                    } finally {
                        key.fill(0)
                        wrongKey.fill(0)
                    }
                    clearArtifacts()
                }
            } catch (_: Exception) {
                failure = true
            } catch (_: LinkageError) {
                failure = true
            }
        }

        return mapOf(
            "passed" to (!failure && results.size == TEST_NAMES.size && results.all { it.status == "PASS" }),
            "durationMs" to (SystemClock.elapsedRealtime() - startedAt),
            "engine" to identity?.toMap(),
            "tests" to results.map { it.toMap() },
        )
    }

    /** Removes only known files within this application's private experimental directory. */
    fun clearArtifacts() {
        val folder = directory
        requireCheck(folder.absoluteFile == folder.canonicalFile, "Unexpected experimental directory path.")
        if (!folder.exists()) return
        requireCheck(folder.isDirectory, "Experimental path is not a directory.")
        val children = folder.listFiles() ?: throw CheckFailure("Cannot list experimental artifacts.")
        for (file in children) {
            requireCheck(file.isFile && file.absoluteFile == file.canonicalFile && file.name in ARTIFACT_NAMES,
                "Unexpected experimental artifact.")
            requireCheck(file.delete(), "Cannot remove an experimental artifact.")
        }
        requireCheck(folder.delete() && !folder.exists(), "Cannot remove the experimental directory.")
    }

    private fun openVerified(file: File, key: ByteArray, create: Boolean): SQLiteDatabase {
        requireCheck(if (create) !file.exists() else file.isFile, "Unexpected database file state.")
        val flags = if (create) SQLiteDatabase.CREATE_IF_NECESSARY else SQLiteDatabase.OPEN_READONLY
        return SQLiteDatabase.openDatabase(file.absolutePath, key, null, flags, preserveDatabase, verificationHook)
    }

    private val verificationHook = object : SQLiteDatabaseHook {
        override fun preKey(connection: SQLiteConnection) {
            connection.executeRaw("PRAGMA cipher_log_level = NONE", null, null)
            val version = connection.executeForString("PRAGMA cipher_version", null, null)
            engineCheck(version == EXPECTED_CIPHER || version == "$EXPECTED_CIPHER community",
                "Unexpected SQLCipher version.")
        }

        override fun postKey(connection: SQLiteConnection) {
            // This hook runs for each native connection before the Android binding configures it.
            engineCheck(connection.executeForString("SELECT sqlite_version()", null, null) == EXPECTED_SQLITE,
                "Unexpected SQLite version.")
            engineCheck(connection.executeForString("PRAGMA cipher_provider", null, null) == "libtomcrypt",
                "Unexpected cryptographic provider.")
            engineCheck(connection.executeForString("PRAGMA cipher_provider_version", null, null) == "1.18.2",
                "Unexpected cryptographic provider version.")
            engineCheck(connection.executeForLong("PRAGMA cipher_status", null, null) == 1L,
                "SQLCipher encryption is inactive.")
            connection.executeRaw("PRAGMA temp_store = MEMORY", null, null)
            engineCheck(connection.executeForLong("PRAGMA temp_store", null, null) == 2L,
                "Temporary storage is not configured in memory.")
            connection.executeForLong("SELECT count(*) FROM sqlite_master", null, null)
            engineCheck(connection.executeForLong("PRAGMA cipher_status", null, null) == 1L,
                "SQLCipher encryption check failed after schema read.")
        }
    }

    private fun verifyRecords(database: SQLiteDatabase) {
        database.query("SELECT id, label, note FROM records ORDER BY id").use { cursor ->
            for ((index, record) in RECORDS.withIndex()) {
                requireCheck(cursor.moveToNext(), "Expected record is missing.")
                requireCheck(cursor.getLong(0) == (index + 1).toLong() &&
                    cursor.getString(1) == record.first && cursor.getString(2) == record.second,
                    "Fictional record verification failed.")
            }
            requireCheck(!cursor.moveToNext(), "Unexpected additional records.")
        }
    }

    private fun scalar(database: SQLiteDatabase, sql: String): String = database.query(sql).use { cursor ->
        requireCheck(cursor.moveToFirst() && !cursor.isNull(0), "Required engine metadata is unavailable.")
        cursor.getString(0)
    }

    private fun snapshot(file: File): FileSnapshot {
        requireCheck(file.isFile, "Original database is missing.")
        val metadata = Os.stat(file.absolutePath)
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buffer = ByteArray(8192)
            var count = input.read(buffer)
            while (count != -1) {
                digest.update(buffer, 0, count)
                count = input.read(buffer)
            }
        }
        return FileSnapshot(metadata.st_dev, metadata.st_ino, metadata.st_size,
            digest.digest().joinToString("") { "%02x".format(it) })
    }

    private fun requireCheck(condition: Boolean, message: String) {
        if (!condition) throw CheckFailure(message)
    }

    private fun engineCheck(condition: Boolean, message: String) {
        // The binding disposes connections when SQLiteException is thrown from an open hook.
        if (!condition) throw EngineCheckFailure(message)
    }

    private fun safeError(error: Exception): String = when (error) {
        is CheckFailure, is EngineCheckFailure -> error.message ?: "Check failed."
        else -> "Operation failed (${error.javaClass.simpleName})."
    }

    private class CheckFailure(message: String) : Exception(message)
    private class EngineCheckFailure(message: String) : SQLiteException(message)

    private data class FileSnapshot(val device: Long, val inode: Long, val size: Long, val sha256: String)

    private data class EngineIdentity(val cipher: String, val sqlite: String, val provider: String, val providerVersion: String) {
        fun toMap() = mapOf("cipher" to cipher, "sqlite" to sqlite, "provider" to provider, "providerVersion" to providerVersion)
    }

    private data class TestResult(val name: String, val status: String, val durationMs: Long, val error: String? = null) {
        fun toMap() = mapOf("name" to name, "status" to status, "durationMs" to durationMs, "error" to error)
    }

    companion object {
        private const val EXPECTED_CIPHER = "4.22.0"
        private const val EXPECTED_SQLITE = "3.55.0"
        private val RECORDS = listOf("Example Alpha" to "Fictional note A", "Example Beta" to "Fictional note B")
        private val ARTIFACT_NAMES = listOf("engine-probe.db", "records.db", "plain-copy.db")
            .flatMap { name -> listOf(name, "$name-wal", "$name-shm", "$name-journal") }.toSet()
        private val TEST_NAMES = listOf(
            "Native library loading", "SQLCipher engine identification", "Encrypted database creation",
            "Fictional record insertion", "Database closing", "Reopening with the correct key",
            "Verification of inserted records", "Rejection of an incorrect key", "Incorrect-key file preservation",
            "Ordinary SQLite rejection", "Safe artifact cleanup",
        )
    }
}
