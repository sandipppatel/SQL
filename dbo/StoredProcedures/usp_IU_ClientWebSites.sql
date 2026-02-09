CREATE PROCEDURE [usp_IU_ClientWebSites]
-- =============================================
-- Author		: Nehal
-- Create date	: 01-06-2015
-- Description	: Insert Client WebSites 
-- Parameters	: Exec [usp_IU_ClientWebSites] 'Test',0,23
-- =============================================
-- Add the parameters for the stored procedure here		
	   @ClientWebsiteText VARCHAR(100) = ''
	  ,@ClientWebsiteID INT = 0	  
	  ,@ClientID INT = 0	 
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	DECLARE @ID INT		
	
	IF(@ClientID=0)
		BEGIN
			INSERT INTO [dbo].[ClientWebsite]
			  ( 
				  [ClientWebsiteText]
				 ,[ClientID]
			  )  
			VALUES 
			  (            
				 RTRIM(LTRIM(@ClientWebsiteText))
				,@ClientID
			  ) 
			  Set  @ID=IDENT_CURRENT('ClientWebsite')
		END
	ELSE
		BEGIN
			UPDATE  [dbo].[ClientWebsite]
				SET ClientWebsiteText = RTRIM(LTRIM(@ClientWebsiteText)),
					ClientID = @ClientID
				WHERE ClientWebsiteID = @ClientWebsiteID
			SET @ID = @ClientWebsiteID
		END
	
	SELECT  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

