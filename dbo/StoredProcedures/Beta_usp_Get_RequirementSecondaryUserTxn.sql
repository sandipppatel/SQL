


CREATE PROCEDURE [Beta_usp_Get_RequirementSecondaryUserTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 07/26/2017
	-- Description	: Get the requirement secondary TL and AM
	--Parameters	: Exec [Beta_usp_Get_RequirementSecondaryUserTxn] @RequirementID=122355
	-- =============================================
	@RequirementID INT
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT STL.RequirementID
			,STL.TeamLeadID
			,STL.AccountManagerID
			,ISNULL(TL.DisplayUserName,'-') as TeamLead
			,ISNULL(AM.DisplayUserName,'-') as AccountManager
			,ISNULL(SDM.DisplayUserName,'-') as SDM
			 from RequirementSecondaryUserTxn STL with(nolock)
			left join UserMaster TL with(nolock) on TL.UserID=stl.teamLeadID
			left join UserMaster AM  with(nolock) on AM.UserID=stl.AccountMAnagerID
			left join UserMaster SDM  with(nolock) on SDM.UserID=stl.SDMID
			Where STL.RequirementID=@RequirementID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

