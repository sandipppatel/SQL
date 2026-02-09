

CREATE PROCEDURE [Beta_usp_IU_RefTypeMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update RefTypeMaster for individual 
/*
	Parameters	: Exec [Usp_IU_RefTypeMaster] 1,N'Personal'
*/
-- =============================================
	@RefTypeID INT = 0
	,@RefTypeText VARCHAR(50) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@RefTypeText <> ''
				AND @RefTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM RefTypeMaster WITH (NOLOCK)
						WHERE RefTypeID = @RefTypeID
						)
					)
				BEGIN
					INSERT INTO [dbo].RefTypeMaster (RefTypeText,CompanyID )
					VALUES (@RefTypeText,@CompanyID )

					SET @ID = IDENT_CURRENT('RefTypeMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].RefTypeMaster
						SET RefTypeText = @RefTypeText,CompanyID=@CompanyID
					WHERE RefTypeID = @RefTypeID

					SET @ID = @RefTypeID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

