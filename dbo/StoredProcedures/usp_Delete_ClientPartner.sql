


CREATE PROCEDURE [usp_Delete_ClientPartner]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 15-07-2016
	-- Description	: Delete ClientPartner for individual 
	-- Parameters	: Exec [Usp_Delete_ClientPartner] @ClientPartnerID = '1,'
	-- =============================================
	@ClientPartnerID varchar(500) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT

		IF (@ClientPartnerID IS NOT NULL AND @ClientPartnerID <> '')
		BEGIN
			 --SET @ClientPartnerID = CASE WHEN RIGHT(RTRIM(@ClientPartnerID),1) = ',' THEN  SUBSTRING(RTRIM(@ClientPartnerID),1,LEN(RTRIM(@ClientPartnerID))-1)
				--		WHEN LEFT(LTRIM(@ClientPartnerID),1) = ',' THEN  SUBSTRING(RTRIM(@ClientPartnerID),2,LEN(RTRIM(@ClientPartnerID))-1) END

			 --DECLARE @Query NVARCHAR(max) = 'Delete from ClientPartner WHERE ClientPartnerID in ('+ @ClientPartnerID +')'
			 --EXECUTE SP_EXECUTESQL @Query
			 --Below added by Nehal T
			DELETE
			FROM ClientPartner
			WHERE ClientPartnerID IN (SELECT ITEM FROM DelimitedSplit8K(@ClientPartnerID,','))

			SET @ID = 1
			SELECT @ID
		END

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

