  
CREATE PROCEDURE[dbo].[Usp_SC_RequirementAssign_SA_SP_TraditionalStaffing]   
/*  
  Author  : Haresh Kyada  
  Created date: 17/01/2022  
  Description : Procedure is useful for getting requirements on dashboard for SA and SP traditional staffing  
  Parameters : Exec [Usp_SC_RequirementAssign_SA_SP_TraditionalStaffing]   
*/  
  
@ClientID INT= 0,  
@CompanyID INT= 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  
             SET NOCOUNT ON;  
             DECLARE @CID INT = 0      
     
  
    IF(@ClientID=227)--pfizer
		BEGIN
		 select @CompanyID = KeyValue from AppConfig  where keytext = 'RCI.Company.SourceAbled';  
		END
   -- IF @ClientID > 0  
   --  BEGIN  
   --   SELECT @CID = ISNULL(ClientID,-1) from TalentArbor.dbo.ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID        
   --  END  
   SELECT DISTINCT  
    RM.RequirementID,  
    RM.RequirementCode,  
    'SA' as Source  
            FROM REQUIREMENTMASTER RM WITH (NOLOCK)  
    INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN RequirementUserTxn rul WITH (NOLOCK) ON rul.RequirementID = rm.RequirementID  
    WHERE rul.IsTLApproved = 1  
     AND rul.IsRCApproved = 1  
     AND NOT EXISTS( SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK) WHERE PipeLinedRequirementID = RM.RequirementID)  
     AND RM.ClientID = @ClientID  
                    AND RST.StatusID = 1 AND RM.CompanyID = @CompanyID         
   -- UNION  
   -- SELECT DISTINCT  
   --  RM.RequirementID,  
   --  RM.RequirementCode,  
   --  'SP' as Source  
   -- FROM TalentArbor.dbo.REQUIREMENTMASTER RM WITH (NOLOCK)    
   --  INNER JOIN TalentArbor.dbo.RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID  
   --  LEFT OUTER JOIN TalentArbor.dbo.RequirementUserTxn rul WITH (NOLOCK) ON rul.RequirementID = rm.RequirementID                          
   --  WHERE rul.IsTLApproved = 1  
            --     AND rul.IsRCApproved = 1  
            --     AND NOT EXISTS (SELECT 1 FROM TalentArbor.dbo.RequirementPipelinetxn WITH (NOLOCK)WHERE PipeLinedRequirementID = RM.RequirementID)                            
   --  AND RM.ClientID = @CID  
   --  AND RST.StatusID IN (1);         
                          
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

