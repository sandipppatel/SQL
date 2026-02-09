CREATE PROCEDURE [Beta_usp_Requirement_SDMLogList] 
/*
	Author		:	Shailesh Desai 
	Created date:	06/Feb/2023
	Description	:	Requirement SDM List 
 	Parameters	:	EXEC	 [dbo].[Beta_usp_Requirement_SDMLogList]
							@RequirementID  = 1
							
*/
@RequirementID int = 0

AS

BEGIN
  BEGIN TRY
	 SET NOCOUNT ON
		
		SELECT RM.RequirementCode
				,RM.RequirementID
				,ISNULL(NUM.DisplayUserName,'-') AS SDMName
				,ISNULL(OUM.DisplayUserName,'-') AS OldSDMName
				,ISNULL(UM.DisplayUserName,'-') AS DisplayUserName
				,SD.RequirementID
				,FORMAT(SD.CreatedDate,'MM/dd/yyyy hh:mm:ss tt') AS CreatedDate				
		FROM RequirementSDMLogTXN SD WITH(NOLOCK) 
		Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = SD.RequirementID
		LEFT Join UserMaster NUM WITH(NOLOCK) ON NUM.UserID = SD.NewSDMID
		LEFT Join UserMaster OUM WITH(NOLOCK) ON OUM.UserID = SD.OldSDMID
		LEFT Join UserMaster UM WITH(NOLOCK) ON UM.UserID = SD.CreatedBy
		WHERE SD.RequirementID = @RequirementID
		    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

