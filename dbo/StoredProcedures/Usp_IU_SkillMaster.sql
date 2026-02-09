CREATE PROCEDURE [Usp_IU_SkillMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 21-01-2016
-- Description	: Insert or update SkillMaster for individual 
/*
	Parameters	: Exec [Usp_IU_SkillMaster] 1,N'Account Reconciliation'
*/
-- =============================================
	@SkillID INT = 0
	,@SkillName VARCHAR(1000) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@SkillName <> ''
				AND @SkillName IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM SkillMaster WITH (NOLOCK)
						WHERE SkillID = @SkillID
						)
					)
			BEGIN
				INSERT INTO [dbo].SkillMaster (SkillName)
				VALUES (@SkillName)

				SET @ID = IDENT_CURRENT('SkillMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].SkillMaster
				SET SkillName = @SkillName
				WHERE SkillID = @SkillID

				SET @ID = @SkillID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0 ;
	END CATCH;
END

GO

