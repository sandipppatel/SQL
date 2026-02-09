

CREATE PROCEDURE [Beta_usp_IU_BusinessTypeMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: Insert or update BusinessTypeMaster for individual 
	-- Parameters	: Exec [Usp_IU_BusinessTypeMaster] 1,N'Contingent'
	-- =============================================
		@BusinessTypeID INT=0
		,@BusinessTypeText VARCHAR(100)=null
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@BusinessTypeText<>'' and @BusinessTypeText is not null)
		BEGIN

			IF ( @BusinessTypeID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM BusinessTypeMaster
						WHERE BusinessTypeID = @BusinessTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].BusinessTypeMaster (BusinessTypeText,CompanyID)
				VALUES (RTRIM(LTRIM(@BusinessTypeText)),@CompanyID)

				SET @ID = IDENT_CURRENT('BusinessTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].BusinessTypeMaster
				SET BusinessTypeText = RTRIM(LTRIM(@BusinessTypeText))
				,CompanyID=@CompanyID
				WHERE BusinessTypeID = @BusinessTypeID

				SET @ID = @BusinessTypeID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

