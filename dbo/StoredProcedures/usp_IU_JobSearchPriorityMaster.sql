CREATE PROCEDURE [usp_IU_JobSearchPriorityMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 20-01-2016
-- Description	: Insert or update JobSearchPriorityMaster for individual 
/*
	Parameters	: Exec [Usp_IU_JobSearchPriorityMaster]
				   @JobSearchPriorityID=1
				  ,@JobSearchPriorityText=N'Actively Looking'
*/
-- =============================================
@JobSearchPriorityID INT = 0
,@JobSearchPriorityText VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@JobSearchPriorityText <> ''
				AND @JobSearchPriorityText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM JobSearchPriorityMaster WITH (NOLOCK)
						WHERE JobSearchPriorityID = @JobSearchPriorityID
						)
					)
			BEGIN
				INSERT INTO [dbo].JobSearchPriorityMaster (JobSearchPriorityText)
				VALUES (@JobSearchPriorityText)

				SET @ID = IDENT_CURRENT('JobSearchPriorityMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].JobSearchPriorityMaster
				SET JobSearchPriorityText = @JobSearchPriorityText
				WHERE JobSearchPriorityID = @JobSearchPriorityID

				SET @ID = @JobSearchPriorityID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

