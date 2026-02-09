

CREATE PROCEDURE [Beta_usp_IU_ClientAccountType]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/12/2017
-- Description	: Insert or update ClientAccountType for individual 
/* 
	Parameters	: Exec [Usp_IU_ClientAccountType] 
					@ClientAccountTypeID=1
					,@Perfix=N'RCI'
					,@ClientAccountName=N'Rangam Consultant Inc.'
*/
-- =============================================
	@ClientAccountTypeID INT
	,@Perfix VARCHAR(50) = NULL
	,@ClientAccountName VARCHAR(500) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@ClientAccountTypeID=0 OR
				NOT EXISTS (SELECT 1 FROM ClientAccountType WITH (NOLOCK) WHERE ClientAccountTypeID = @ClientAccountTypeID
					))
			BEGIN
				INSERT INTO [dbo].ClientAccountType (Perfix,ClientAccountName,CompanyID)
					VALUES (RTRIM(LTRIM(@Perfix)),RTRIM(LTRIM(@ClientAccountName)),@CompanyID)
				SET @ID = IDENT_CURRENT('ClientAccountType')
			END
		ELSE
			BEGIN
				UPDATE [dbo].ClientAccountType
					SET Perfix = RTRIM(LTRIM(@Perfix))
						,ClientAccountName = RTRIM(LTRIM(@ClientAccountName))
						,CompanyID=@CompanyID
					WHERE ClientAccountTypeID = @ClientAccountTypeID
				SET @ID = @ClientAccountTypeID
			END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

