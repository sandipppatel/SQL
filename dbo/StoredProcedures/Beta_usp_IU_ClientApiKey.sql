CREATE PROCEDURE [Beta_usp_IU_ClientApiKey]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 09/12/2017
	-- =============================================
	@CompanyID INT=0
	,@IsClientKey BIT=0
	,@IsActive BIT = 0
	,@ClientKey VARCHAR(100)= NULL
	,@ClientSecret VARCHAR(100)= NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@CompanyID>0 AND EXISTS(SELECT 1 FROM CompanyMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID))
			BEGIN
				UPDATE ClientApiKey SET IsActive=@IsActive WHERE CompanyID=@CompanyID
				IF(@IsClientKey=1)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM ClientApiKey WITH(NOLOCK) WHERE CompanyID=@CompanyID)
							BEGIN
								INSERT INTO ClientApiKey(CompanyID,ClientKey,ClientSecret,IsActive)
								VALUES(@CompanyID,@ClientKey,@ClientSecret,@IsActive)
							END
						ELSE
							BEGIN
								UPDATE ClientApiKey
								SET ClientKey=@ClientKey
								,ClientSecret=@ClientSecret								
								WHERE CompanyID=@CompanyID
							END
					END				
			END 
		
		SELECT @CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

