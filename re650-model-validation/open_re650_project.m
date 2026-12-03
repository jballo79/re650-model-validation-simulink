function project = open_re650_project()
%OPEN_RE650_PROJECT Open this copy without replacing another active project.
root = fileparts(mfilename('fullpath'));
assert(~isMATLABReleaseOlderThan('R2026b'), 'RE650Project:Release', ...
    'This project is supplied and checked for MATLAB/Simulink R2026b or newer.');
assert(license('test', 'Simulink'), 'RE650Project:Simulink', ...
    'An installed and available Simulink license is required.');
existing = matlab.project.rootProject;
if ~isempty(existing)
    actual = char(java.io.File(char(existing.RootFolder)).getCanonicalPath());
    expected = char(java.io.File(root).getCanonicalPath());
    assert(strcmp(actual, expected), 'RE650Project:OtherProject', ...
        ['Another MATLAB project is open. Use a fresh MATLAB session or close ' ...
         'that project after resolving its unsaved work, then open this copy.']);
    project = existing;
else
    project = openProject(root);
end
end
