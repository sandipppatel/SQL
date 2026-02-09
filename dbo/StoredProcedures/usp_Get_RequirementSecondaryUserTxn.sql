

CREATE PROCEDURE [usp_Get_RequirementSecondaryUserTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 07/26/2017
	-- Description	: Get the requirement secondary TL and AM
	--Parameters	: Exec [usp_Get_RequirementSecondaryUserTxn] 
	-- =============================================
	@RequirementID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		select STL.RequirementID
			,STL.TeamLeadID
			,STL.AccountManagerID
			,TL.DisplayUserName as TeamLead
			,AM.DisplayUserName as AccountManager
			 from RequirementSecondaryUserTxn STL with(nolock)
			left join UserMaster TL with(nolock) on TL.UserID=stl.teamLeadID
			left join UserMaster AM  with(nolock) on AM.UserID=stl.AccountMAnagerID
			Where STL.RequirementID=@RequirementID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

