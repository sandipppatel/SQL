

CREATE PROCEDURE [Beta_usp_Get_CRA_ClientAccount] 
--	Author		: Haresh Kyada
--	CreatedOn	: 03/04/2019
--	Description	: Get Client Account From SelectionID...............				
--	Parameters	: EXEC  [dbo].[Beta_usp_Get_CRA_ClientAccount] 1,3709928,1,0
					
@SelectionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		SELECT clm.ClientAccountTypeID,S.CompanyID,S.CandidateID,S.RequirementID
			FROM Selection s WITH(NOLOCK)
			INNER JOIN RequirementMaster rm with(nolock) on rm.RequirementID=s.RequirementID
			LEFT OUTER JOIN ClientMaster clm with(nolock) on rm.ClientID=clm.ClientID
			
		WHERE s.SelectionID=@SelectionID
			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

