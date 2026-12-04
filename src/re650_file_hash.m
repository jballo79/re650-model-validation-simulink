function digest = re650_file_hash(path)
%RE650_FILE_HASH SHA-256 without changing the source file.
stream = fopen(path, 'rb');
assert(stream ~= -1, 'Cannot read %s', path);
cleanup = onCleanup(@() fclose(stream));
engine = java.security.MessageDigest.getInstance('SHA-256');
while ~feof(stream)
    engine.update(fread(stream, 1048576, '*uint8'));
end
digest = lower(reshape(dec2hex(typecast(engine.digest(), 'uint8'), 2).', 1, []));
end
