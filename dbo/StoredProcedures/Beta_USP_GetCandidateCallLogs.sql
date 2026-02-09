CREATE PROCEDURE [dbo].[Beta_USP_GetCandidateCallLogs]


--- Author : Abhishek Thakur, -- Update ON : 30 September 2025
    @CandidateID INT,
    @CompanyID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT    
        ccTxn.CandidateCallConversationTxnID,  
        tm.TemplateTitle,  
        cc.CallSummary,  
        FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate,  
        rm.RequirementID,  
        rm.RequirementCode,  
        um.DisplayUserName AS CallLogBy,  
        um.UserID AS CallLogByID,  
        'TA Recruiter Logs' AS SourceLog,  
        COUNT(1) OVER() AS TotalCount  
    FROM dbo.CallConversation cc WITH (NOLOCK)  
    LEFT JOIN dbo.TemplateMaster tm WITH (NOLOCK) ON tm.TemplateID = cc.TemplateID  
    INNER JOIN dbo.CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID  
    INNER JOIN dbo.RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = ccTxn.RequirementID  
    INNER JOIN dbo.UserMaster um WITH (NOLOCK) ON um.UserID = ccTxn.UserID  
    WHERE ccTxn.CandidateID = @CandidateID  
      AND ccTxn.CompanyID = @CompanyID  
    ORDER BY ccTxn.CandidateCallConversationDate DESC;
END;

GO

