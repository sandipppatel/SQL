CREATE PROCEDURE [Usp_IU_SkillTypeMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 21-01-2016
-- Description	: Insert or update SkillTypeMaster for individual 
/*	
	Parameters	: Exec [Usp_IU_SkillTypeMaster] 
*/
-- =============================================
	@SkillTypeID INT = 0
	,@SkillTypeText VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@SkillTypeText <> ''
				AND @SkillTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SkillTypeMaster WITH (NOLOCK)
						WHERE SkillTypeID = @SkillTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].SkillTypeMaster (SkillTypeText)
				VALUES (@SkillTypeText)

				SET @ID = IDENT_CURRENT('SkillTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SkillTypeMaster
				SET SkillTypeText = @SkillTypeText
				WHERE SkillTypeID = @SkillTypeID

				SET @ID = @SkillTypeID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

