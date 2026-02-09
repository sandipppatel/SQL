

CREATE PROCEDURE [Usp_SC_IU_JobTitleMaster]
-- =============================================
-- Author		: Sunil Patel
-- Create date	: 18th April 2022
-- Description	: Insert or update JobTitleMaster for individual 
-- EXEC [Usp_IU_JobTitleMaster] 0 ,'developer'
-- =============================================
@JobTitleID INT = 0 OUTPUT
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
			----
			IF EXISTS(Select 1 from JobTitleMaster WITH (NOLOCK)
						WHERE JobTitleText = @JobTitleText ) 
					BEGIN
						Select @JobTitleID = JobTitleID --, 'Job Title is already existed!' as [Message] 
								from JobTitleMaster WITH (NOLOCK)
							WHERE JobTitleText = @JobTitleText 
						SET @ID = @JobTitleID
			END	
			ELSE
			BEGIN
					IF (NOT EXISTS (
								SELECT 1 
								FROM JobTitleMaster WITH (NOLOCK)
								WHERE JobTitleID = @JobTitleID
								)
							)
					BEGIN
				
						INSERT INTO [dbo].JobTitleMaster (JobTitleText)
						VALUES  (RTRIM(LTRIM(@JobTitleText)))

						SET @ID = IDENT_CURRENT('JobTitleMaster')
						SET @JobTitleID = @ID
					END
					ELSE
					BEGIN
						UPDATE [dbo].JobTitleMaster
						SET JobTitleText = (RTRIM(LTRIM(@JobTitleText)))
						WHERE JobTitleID = @JobTitleID

						SET @ID = @JobTitleID
					END
				END
		END
		--SELECT @ID
	END TRY

	BEGIN CATCH
	 select 0;
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

