CREATE PROCEDURE [usp_IU_IntensityType]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Insert/update dbo.IntensityType
-- Parameters	: Exec [usp_IU_IntensityType] @IntensityTypeID = 1, @IntensityType = 'Test'
-- =============================================
-- Parameters for IntensityType Table   
 @IntensityTypeID int =0 
,@IntensityTypeText varchar(50) = NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.IntensityType  Table    ---- */
			IF( 
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.IntensityType WITH(NOLOCK)
						WHERE IntensityTypeID = @IntensityTypeID
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[IntensityType]
							 (IntensityTypeText)					 
						 VALUES( @IntensityTypeText)
						
						SET @ID = IDENT_CURRENT('IntensityType')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[IntensityType]
							   SET IntensityTypeText =  @IntensityTypeText	
							 WHERE IntensityTypeID= @IntensityTypeID
							 
							 SET @ID = @IntensityTypeID
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

