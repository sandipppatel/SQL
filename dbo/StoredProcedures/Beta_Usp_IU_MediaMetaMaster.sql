
CREATE PROCEDURE [Beta_Usp_IU_MediaMetaMaster]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 30-July-2019	
-- Description	: Insert/update MediaMetaMaster
-- Parameters	: Exec [Beta_Usp_IU_MediaMetaMaster] 8,'test 3','test 3'
-- =============================================
-- Add the parameters for the stored procedure here	
		@MediaMetaMasterID	  INT			= 0
       ,@MediaMasterID        INT           = 0
	  ,@MetaKeywords		 VARCHAR(2000) = NULL
	  ,@MetaDescription	     VARCHAR(2000) = NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	IF(@MediaMasterID <> 0)		
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM MediaMetaMaster WITH(NOLOCK) WHERE MediaMasterID = @MediaMasterID AND MediaMetaMasterID = @MediaMetaMasterID))
				BEGIN
					INSERT INTO [dbo].MediaMetaMaster
						( 
						MediaMasterID
						,MetaKeywords
						,MetaDescription
						)  
					VALUES 
						(        
						 @MediaMasterID
						,@MetaKeywords
						,@MetaDescription
						) 
				END;
			ELSE
				BEGIN
					UPDATE  [dbo].MediaMetaMaster 
					 SET 
						 MetaKeywords=@MetaKeywords
						,MetaDescription=@MetaDescription
					 WHERE MediaMasterID=@MediaMasterID AND MediaMetaMasterID =  @MediaMetaMasterID
				END;
		END;
	SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

