CREATE PROCEDURE [usp_IU_GrossProfitMarginIncentiveTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Insert/update dbo.GrossProfitMarginIncentiveTypeMaster
-- Parameters	: Exec [usp_IU_GrossProfitMarginIncentiveTypeMaster] 
-- Select * from GrossProfitMarginIncentiveTypeMaster
-- =============================================
-- Parameters for GrossProfitMarginIncentiveTypeMaster Table   
 @GPMIncentiveTypeID int =0 
,@GPMIncentiveTypeText varchar(50) = NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.GrossProfitMarginIncentiveTypeMaster  Table    ---- */
			IF( 
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.GrossProfitMarginIncentiveTypeMaster WITH(NOLOCK)
						WHERE GPMIncentiveTypeID = @GPMIncentiveTypeID
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[GrossProfitMarginIncentiveTypeMaster]
							 ([GPMIncentiveTypeText])
						 VALUES( @GPMIncentiveTypeText)
						
						SET @ID = IDENT_CURRENT('GrossProfitMarginIncentiveTypeMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[GrossProfitMarginIncentiveTypeMaster]
							   SET GPMIncentiveTypeText =  @GPMIncentiveTypeText
							 WHERE GPMIncentiveTypeID= @GPMIncentiveTypeID
							 
							 SET @ID = @GPMIncentiveTypeID
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

