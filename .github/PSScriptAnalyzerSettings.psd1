@{
    ExcludeRules = @(
        # The setup scripts report progress on screen and are run by hand.
        'PSAvoidUsingWriteHost', 'PSAvoidUsingPositionalParameters',
        'PSUseSingularNouns', 'PSUseShouldProcessForStateChangingFunctions',
        # Oh My Posh is loaded with Invoke-Expression, as its documentation says.
        'PSAvoidUsingInvokeExpression',
        # -CheckOnly is read inside a function, which this rule does not see.
        'PSReviewUnusedParameter'
    )
}
