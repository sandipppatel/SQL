

CREATE PROCEDURE [Beta_usp_GetAll_KPIConfigMasterForRole]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 26-09-2019
-- Description	: Get All Record of dbo.KpiConfigMaster
--Parameters	: Exec [Beta_usp_GetAll_KPIConfigMasterForRole] 
-- =============================================
@RoleID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT 	* FROM KpiLableMaster KPI With(NoLock) 
		INNER JOIN KPILabelTxn txn With(NoLock) ON KPI.KpiLableID = txn.KpiLableID	
		WHERE txn.RoleID=@RoleID And KPI.CompanyID=@CompanyID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

