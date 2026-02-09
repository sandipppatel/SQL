

CREATE PROCEDURE [Beta_usp_IU_JobSearchPriorityMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update JobSearchPriorityMaster for individual 
/*
	Parameters	: Exec [Usp_IU_JobSearchPriorityMaster]
				   @JobSearchPriorityID=1
				  ,@JobSearchPriorityText=N'Actively Looking'
*/
-- =============================================
@JobSearchPriorityID INT = 0
,@JobSearchPriorityText VARCHAR(100) = NULL
,@CompanyID TINYINT=NULL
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
				INSERT INTO [dbo].JobSearchPriorityMaster (JobSearchPriorityText,CompanyID )
				VALUES (@JobSearchPriorityText,@CompanyID )

				SET @ID = IDENT_CURRENT('JobSearchPriorityMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].JobSearchPriorityMaster
					SET JobSearchPriorityText = @JobSearchPriorityText
						,CompanyID=@CompanyID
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

