


CREATE PROCEDURE [Beta_usp_IU_IncentiveTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 09-09-2019
	-- Description	: Insert or update IncentiveTypeMaster
	-- Parameters	: Exec [Beta_usp_IU_IncentiveTypeMaster] 1,N'Contingent'
	-- =============================================
@IncentiveTypeID INT=0
,@IncentiveTypeText VARCHAR(50)=null
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@IncentiveTypeText <> '' and @IncentiveTypeText is not null)
		BEGIN

			IF ( @IncentiveTypeID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM IncentiveTypeMaster WITH (NOLOCK) 
						WHERE IncentiveTypeID = @IncentiveTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].IncentiveTypeMaster (IncentiveTypeText,CompanyID)
				VALUES (RTRIM(LTRIM(@IncentiveTypeText)),@CompanyID)

				SET @ID = IDENT_CURRENT('IncentiveTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].IncentiveTypeMaster
				SET IncentiveTypeText = RTRIM(LTRIM(@IncentiveTypeText))				
				WHERE IncentiveTypeID = @IncentiveTypeID

				SET @ID = @IncentiveTypeID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

