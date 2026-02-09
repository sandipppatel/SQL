CREATE PROCEDURE [dbo].[USP_SC_LinkedServer_CandidatePhone_Communication]             
/*            
 Author  : Sandip Patel 
 Created date: 06-Jan-2026
 Description : Candiate Phone communication             
                 
 Parameters : EXEC  [dbo].[USP_SC_LinkedServer_CandidatePhone_Communication]             
      @LinkID = 'CBB79957-248E-4C58-80C3-D9D3E3C67685'
            
Update History :-            
------------------------------------------------------------------------------------------------            
SrNo.                        UpdatedDate                  UpdatedBy                     Description            
  
*/            
 @LinkID uniqueidentifier = NULL  
 AS            
     BEGIN            
         BEGIN TRY            
             SET NOCOUNT ON;            
 
            SELECT ccTxn.CandidateCallConversationTxnID,            
                            tm.TemplateTitle,            
                            cc.CallSummary   ,                                     
                            FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate,            
                            rm.RequirementID,            
                            rm.RequirementCode,            
                            UM.RoleID,            
                            Um.DisplayUserName  AS CallLogby,            
                            NULL AS CallLogByID,            
                            0 AS IsRangamWorks,
                            JobTitleText as JobTitle
                     FROM CallConversation cc WITH (nolock)            
                          LEFT JOIN TemplateMaster tm WITH (nolock) ON tm.TemplateID = cc.TemplateID            
                          INNER JOIN CandidateCallConversationTxn ccTxn WITH (nolock) ON ccTxn.CallConversationID = cc.CallConversationID             
                          LEFT JOIN RequirementMaster rm WITH (nolock) ON rm.RequirementID = ccTxn.RequirementID    -- when use just to connect (requirement not selected)        
                          LEFT JOIN JobTitleMaster JTM with(nolock) on rm.JobtitleID= JTM.JobTitleID
                          INNER JOIN UserMaster um WITH (nolock) ON um.UserID = ccTxn.UserID            
                    WHERE EXISTS(Select 1 from CandidateMaster cm with(nolock) WHERE  cm.CandidateID = ccTxn.CandidateID
                    AND CM.LinkID = @LinkID)


    
         END TRY            
         BEGIN CATCH            
             EXEC uspErrorHandling;            
         END CATCH;            
     END;

GO

