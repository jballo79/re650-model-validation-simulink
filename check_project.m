function results = check_project()
%CHECK_PROJECT Run software/physics consistency checks, not a vehicle pass test.
project = open_re650_project();
results = runtests(fullfile(project.RootFolder, 'tests'));
disp(results);
assert(all([results.Passed]) && ~any([results.Incomplete]), ...
    'RE650Project:ChecksFailed', 'At least one simulation test failed or did not complete.');
fprintf('All seven simulation tests passed. This does not establish real-bike accuracy.\n');
end
