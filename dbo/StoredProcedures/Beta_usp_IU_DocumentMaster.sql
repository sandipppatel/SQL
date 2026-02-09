

CREATE PROCEDURE [Beta_usp_IU_DocumentMaster]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 09/13/2017
-- Description	: Insert or update DocumentMaster for individual 
/*
	Parameters	: Exec [Usp_IU_DocumentMaster] 1,N'241 Incident report form'
*/
-- =============================================
	@DocumentID INT = 0
	,@DocumentName VARCHAR(255) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@DocumentName <> ''
				AND @DocumentName IS NOT NULL
				)
		BEGIN
			IF (@DocumentID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM DocumentMaster WITH (NOLOCK)
						WHERE DocumentID = @DocumentID
						)
					)
				BEGIN
					INSERT INTO [dbo].DocumentMaster (DocumentName,CompanyID)
					VALUES (RTRIM(LTRIM(@DocumentName)),@CompanyID)

					SET @ID = IDENT_CURRENT('DocumentMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].DocumentMaster
						SET DocumentName = RTRIM(LTRIM(@DocumentName))
						,CompanyID=@CompanyID
					WHERE DocumentID = @DocumentID

					SET @ID = @DocumentID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

