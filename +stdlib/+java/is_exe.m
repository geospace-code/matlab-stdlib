%% JAVA.IS_EXE
%
% https://docs.oracle.com/en/java/javase/21/docs/api//java.base/java/nio/file/Files.html#isExecutable(java.nio.file.Path)

function y = is_exe(file)

y = isfile(file) && ...
    java.nio.file.Files.isExecutable(javaAbsolutePath(file));

end
