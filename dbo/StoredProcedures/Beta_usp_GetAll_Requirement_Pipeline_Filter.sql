CREATE PROCEDURE [Beta_usp_GetAll_Requirement_Pipeline_Filter]
/*
Author		: Haresh Kyada
Created On	: 11/16/2018
Description	: Get All pipeline Requirement by Client 
Parameters	: EXEC  [dbo].[Beta_usp_GetAll_Requirement_Pipeline_Filter] 39
*/

@CompanyID TINYINT=0
,@ClientID INT =NULL	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		SELECT rm.RequirementID,
			RequirementCode=rm.RequirementCode +' / ' + JTM.JobTitleText +' / '+ 
			CASE WHEN RM.IsRemoteLocation=1 THEN
				'Remote'
			ELSE  
				am.BaseAddress
			END
		FROM RequirementPipelineTxn rt WITH(NOLOCK)
		INNER JOIN RequirementMaster RM WITH(NOLOCK) 
			ON rm.RequirementID=rt.PipeLinedRequirementID
		INNER JOIN JobTitleMaster jtm WITH(NOLOCK)
			ON jtm.JobTitleID=rm.JobTitleID
		LEFT JOIN RequirementLocation RL  WITH(NOLOCK)
			ON rl.RequirementID=rm.RequirementID
		LEFT JOIN Beta_vw_AddressDetail AM  WITH(NOLOCK)
			ON am.AddressID=rl.AddressID
		WHERE ClientID=@ClientID AND rt.IsActive=1
			AND rt.CompanyID=@CompanyID
						
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

