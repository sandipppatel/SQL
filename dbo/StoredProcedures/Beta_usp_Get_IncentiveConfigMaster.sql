


CREATE PROCEDURE [Beta_usp_Get_IncentiveConfigMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 10-09-2019
	-- Description	: IncentiveConfigMaster for individual IncentiveConfigID
	--Parameters	: Exec [Beta_usp_Get_IncentiveConfigMaster] @IncentiveConfigID=1
	-- =============================================
	@CompanyID TINYINT=1
	,@IncentiveConfigID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT IncentiveConfigID
				,ICM.RoleID
				,ICM.Years
				,ICM.Quarters
				,ICM.QuarterStartDate
				,ICM.QuarterEndDate
				,ICM.MarginMin
				,ICM.MarginMax
				,ICM.ProposedAmount
				,ICM.IncentiveTypeID
				,ICM.ConditionID
				,ICM.CompanyID
				,RM.RoleName
				,ITM.IncentiveTypeText
				,CM.ConditionText
			,COUNT(0) over() AS TotalCount
		FROM IncentiveConfigMaster ICM WITH(NOLOCK)
			INNER JOIN IncentiveTypeMaster ITM WITH(NOLOCK)
				ON ICM.IncentiveTypeID=ITM.IncentiveTypeID
			INNER JOIN ConditionMaster CM WITH(NOLOCK)
				ON ICM.ConditionID=CM.ConditionID
			INNER JOIN RoleMaster  RM WITH(NOLOCK)
				ON ICM.RoleID=RM.RoleID
			WHERE IncentiveConfigID=@IncentiveConfigID AND ICM.CompanyID=@CompanyID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

