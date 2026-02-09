

CREATE PROCEDURE [usp_IU_JobTitleMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 20-01-2016
-- Description	: Insert or update JobTitleMaster for individual 
/*
	Parameters	: Exec [Usp_IU_JobTitleMaster] 
					@JobTitleID=1
					,@JobTitleText=N'Identity and Access Management  Consultant'
*/
-- =============================================
@JobTitleID INT = 0
,@JobTitleText VARCHAR(200) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@JobTitleText <> ''
				AND @JobTitleText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM JobTitleMaster WITH (NOLOCK)
						WHERE JobTitleID = @JobTitleID
						)
					)
			BEGIN
				INSERT INTO [dbo].JobTitleMaster (JobTitleText)
				VALUES  (RTRIM(LTRIM(@JobTitleText)))

				SET @ID = IDENT_CURRENT('JobTitleMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].JobTitleMaster
				SET JobTitleText = (RTRIM(LTRIM(@JobTitleText)))
				WHERE JobTitleID = @JobTitleID

				SET @ID = @JobTitleID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

