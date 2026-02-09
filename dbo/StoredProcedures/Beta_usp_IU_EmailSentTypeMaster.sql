

CREATE PROCEDURE [Beta_usp_IU_EmailSentTypeMaster]
-- =============================================
-- Author		:HARESH KYADA
-- Create date	: 09/13/2017
-- Description	: Insert or update EmailSentTypeMaster for individual 
/*  Select * from EmailSentTypeMaster

	Parameters	: Exec [Usp_IU_EmailSentTypeMaster] 1, 'General'
*/
-- =============================================
	@EmailSentTypeID INT = 0
	,@EmailSentTypeText VARCHAR(25) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@EmailSentTypeText <>''
			AND @EmailSentTypeText is not null)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM EmailSentTypeMaster WITH (NOLOCK)
						WHERE EmailSentTypeID = @EmailSentTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].EmailSentTypeMaster (EmailSentTypeText,CompanyID)
				VALUES (RTRIM(LTRIM(@EmailSentTypeText)),@CompanyID)

				SET @ID = IDENT_CURRENT('EmailSentTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].EmailSentTypeMaster
					SET EmailSentTypeText = RTRIM(LTRIM(@EmailSentTypeText))
						,CompanyID=@CompanyID
				WHERE EmailSentTypeID = @EmailSentTypeID

				SET @ID = @EmailSentTypeID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

