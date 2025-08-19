function set_temp_dir()
clear tempdir;
if isunix == true
  setenv('TMPDIR', '/home/shengqing/.MathWorks/temp/');
end
end