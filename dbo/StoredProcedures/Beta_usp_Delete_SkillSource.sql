CREATE PROCEDURE [Beta_usp_Delete_SkillSource]
	-- =============================================
	-- Author		: kruti tur
	-- Create date	: 13-09-2022
	-- Description	: Delete SkillMaster for individual 
	--Parameters	: Exec [Beta_usp_Delete_SkillMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- =============================================

	@SkillSourceID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM [SkillSource] WITH (NOLOCK)
				WHERE SkillSourceID = @SkillSourceID 
				)
		BEGIN
			UPDATE [SkillSource] SET ISDeleted = 1 
			WHERE SkillSourceID = @SkillSourceID

			SET @ID = @SkillSourceID
		END

		SELECT @ID
	END TRY


	BEGIN CATCH
		
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

