
CREATE PROCEDURE [dbo].[usp_IU_DepartmentDetailsInAllTables]
-- =============================================
-- Author		: Ravisha Joshi
-- Create date	: 18/10/2022
-- Description	: Check for department Id in different tables and update it. CAB 8468
/*
	Parameters	: Exec [[usp_IU_DepartmentDetailsInAllTables]] 
*/
-- =============================================
	@DepartmentID INT = 0
	,@NewDepartmentID INT = 0 
	,@ClientId INT = 0
	,@Userid INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@ClientId IS NULL)
		BEGIN
			SET @ClientId = 0
		END
		IF (@DepartmentID IS NULL)
		BEGIN
			SET @DepartmentID = 0
		END
		IF (@NewDepartmentID IS NULL)
		BEGIN
			SET @NewDepartmentID = 0
		END

		IF (@NewDepartmentID <> 0 AND @DepartmentID <> 0 AND @ClientId <> 0)
		BEGIN
			--updating RequirementMaster
			UPDATE RequirementMaster 
			SET DepartmentID = @NewDepartmentID 
			WHERE DepartmentID = @DepartmentID AND ClientID = @ClientId

			--updating ClientHiringManagerMaster
			UPDATE ClientHiringManagerMaster 
			SET DepartmentID = @NewDepartmentID 
			WHERE DepartmentID = @DepartmentID AND ClientID = @ClientId 

			--updating OnboardingCheckListClientMappingTxn
			UPDATE OnboardingCheckListClientMappingTxn 
			SET DepartmentID = @NewDepartmentID 
			WHERE DepartmentID = @DepartmentID AND ClientID = @ClientId
		END
		
		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

