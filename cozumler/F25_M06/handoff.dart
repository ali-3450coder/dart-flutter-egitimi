bool readyForHandoff(bool tests, bool dataProtected, bool instructions) {
  return tests && dataProtected && instructions;
}
