CREATE PROCEDURE [dbo].[GetCandidateCallLogs_RWTeam]
    @CandidateID INT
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
        'RW Team Logs' AS SourceLog,  
        COUNT(1) OVER() AS TotalCount  
    FROM CallConversation cc WITH (NOLOCK)  
    LEFT JOIN TemplateMaster tm WITH (NOLOCK) ON tm.TemplateID = cc.TemplateID  
    INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID  
    INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = ccTxn.RequirementID  
    INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = ccTxn.UserID  
    WHERE ccTxn.CandidateID = @CandidateID  
      AND tm.TemplateID NOT IN (12, 19)  
      AND ccTxn.CandidateCallConversationDate >= DATEADD(hour, -24, GETDATE());
END;

GO

