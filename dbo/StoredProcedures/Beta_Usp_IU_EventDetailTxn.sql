
CREATE PROCEDURE [Beta_Usp_IU_EventDetailTxn]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 11-Oct-2019	
-- Description	: Insert/update Eventdetail txn
-- Parameters	: Exec [Beta_Usp_IU_EventDetailTxn] 8,'test 3','test 3'
-- =============================================
-- Add the parameters for the stored procedure here	
@EventDetailTxnID   INT				= 0,
@MediaMasterID        INT           = 0,
@EventStartDate     DATETIME	   = NULL,
@EventEndDate       DATETIME	  = NULL,
@BoothNo			VARCHAR(250)   = NULL,
@EventAddress		 VARCHAR(2000) = NULL,
@OurRoleInEvent		VARCHAR(500) = NULL,
@GalleryURL			VARCHAR(499) = NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	IF(@MediaMasterID <> 0)		
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM EventDetailTxn WITH(NOLOCK) WHERE MediaMasterID = @MediaMasterID AND EventDetailTxnID = @EventDetailTxnID))
				BEGIN
					INSERT INTO [dbo].EventDetailTxn
						( 
						MediaMasterID
						,StartDate
						,EndDate
						,BoothNo
						,Address
						,OurRoleInEvent
						,GalleryURL
						)  
					VALUES 
						(        
						 @MediaMasterID
						,@EventStartDate
						,@EventEndDate
						,@BoothNo
						,@EventAddress
						,@OurRoleInEvent
						--,@GalleryURL
						,(CASE WHEN RIGHT(RTRIM(@GalleryURL), 1) IN ('/') 
							 THEN RTRIM(@GalleryURL) ELSE RTRIM(@GalleryURL) + '/' END)
						) 
				END;
			ELSE
				BEGIN
					UPDATE  [dbo].EventDetailTxn 
					 SET 
					 	StartDate =@EventStartDate
						,EndDate  =@EventEndDate
						,BoothNo  =@BoothNo
						,Address  =@EventAddress
						,OurRoleInEvent = @OurRoleInEvent
						--,GalleryURL=@GalleryURL
						,GalleryURL = (CASE WHEN RIGHT(RTRIM(@GalleryURL), 1) IN ('/') 
											THEN RTRIM(@GalleryURL) ELSE RTRIM(@GalleryURL) + '/' END)
                                   
					 WHERE MediaMasterID=@MediaMasterID AND EventDetailTxnID =  @EventDetailTxnID
				END;
		END;
	SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

