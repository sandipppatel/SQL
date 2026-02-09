
    
    
    
CREATE PROCEDURE [Usp_SC_Get_CostCenterNumber]    
-- =============================================    
-- Author:  Ravisha Joshi    
-- Create date: 25 Apr 2024    
-- Description: Get all cost center numbers for Overall  program activities tab filters    
-- EXEC Usp_SC_Get_CostCenterNumber 1,0,null    
-- =============================================    
 -- Add the parameters for the stored procedure here  
@ClientID    INT     = 0    
AS    
BEGIN    
 -- SET NOCOUNT ON added to prevent extra result sets from    
 -- interfering with SELECT statements.    
 SET NOCOUNT ON;    
    
    -- Insert statements for procedure here    
 BEGIN TRY    
  DECLARE @ClientIDs VARCHAR(1000) = NULL, @CID INT = 0    
    
      
  IF @ClientID > 0    
  BEGIN    
   select @CID = ISNULL(ClientID,-1) from TalentArbor.dbo.ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID     
      
  END    
  ELSE     
  BEGIN    
   SELECT @ClientIDs = STUFF((SELECT ',' + CAST(CMSP.ClientID as VARCHAR)    
     FROM TalentArbor.dbo.clientAtsTxn CMSP WITH(NOLOCK)    
     INNER JOIN TalentArbor.dbo.ClientMaster CM WITH(NOLOCK) ON CMSP.ClientID = CM.ClientID    
     GROUP BY CMSP.ClientID    
     FOR XML PATH(''), TYPE).value('text()[1]','NVARCHAR(max)'), 1, LEN(','), '')    
   END    
    
  ;WITH CTE AS (SELECT DISTINCT RM.CostCenterNumber FROM RequirementMaster RM WITH(NOLOCK)    
  INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID = RST.RequirementID    
   WHERE RST.StatusID NOT IN (2,12,6,3,15,17) AND RM.CostCenterNumber IS NOT NULL AND RM.CostCenterNumber <> ''    
   AND RM.ClientID = @ClientID    
   UNION     
   SELECT DISTINCT RM.CostCenterNumber FROM TalentArbor.dbo.RequirementMaster RM WITH(NOLOCK)    
   INNER JOIN TalentArbor.dbo.RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID = RST.RequirementID    
   WHERE RM.CostCenterNumber IS NOT NULL AND RM.CostCenterNumber <> ''    
    AND (((@CID IS NULL    
                         OR @CID = 0)    
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND RM.ClientID IN    
       (    
        SELECT Data    
        FROM dbo.Split(@ClientIDs, ',')    
       )))    
                       OR ((@CID IS NOT NULL    
                            AND @CID > 0)    
                           AND RM.ClientID = @CID))    
        
        AND RST.StatusID <> 10)    
            
       
   select *, COUNT(0) OVER() AS TotalCount from CTE;    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH    
    
 SET NOCOUNT OFF;    
END

GO

