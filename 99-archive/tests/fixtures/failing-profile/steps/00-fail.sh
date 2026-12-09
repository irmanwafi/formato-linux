step_title() {
  printf 'Deliberate failure'
}

step_plan() {
  false
  printf 'continued after a failed command\n'
}

step_apply() {
  false
  printf 'continued after a failed command\n'
}
