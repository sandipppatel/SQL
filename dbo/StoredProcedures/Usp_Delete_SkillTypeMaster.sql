CREATE PROCEDURE [Usp_Delete_SkillTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Delete SkillTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_SkillTypeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@SkillTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SkillTypeMaster WITH (NOLOCK)
				WHERE SkillTypeID = @SkillTypeID
				)
		BEGIN
			DELETE
			FROM SkillTypeMaster
			WHERE SkillTypeID = @SkillTypeID

			SET @ID = @SkillTypeID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

