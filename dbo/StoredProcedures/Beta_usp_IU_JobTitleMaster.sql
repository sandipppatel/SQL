

CREATE PROCEDURE [Beta_usp_IU_JobTitleMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update JobTitleMaster for individual 
/*
	Parameters	: Exec [Usp_IU_JobTitleMaster] 
					@JobTitleID=1
					,@JobTitleText=N'Identity and Access Management  Consultant'
*/
-- =============================================
@JobTitleID INT = 0
,@JobTitleText VARCHAR(200) = NULL
,@CompanyID TINYINT=NULL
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
							OR JobTitleText=@JobTitleText
						)
					)
			BEGIN
				INSERT INTO [dbo].JobTitleMaster (JobTitleText,CompanyID )
				VALUES  (RTRIM(LTRIM(@JobTitleText)),@CompanyID )

				SET @ID = IDENT_CURRENT('JobTitleMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].JobTitleMaster
					SET JobTitleText = (RTRIM(LTRIM(@JobTitleText)))
						,CompanyID=@CompanyID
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

