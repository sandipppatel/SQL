


CREATE PROCEDURE [Usp_IU_RegionMaster]
-- =============================================
-- Author		: Nehal T
-- Create date	: 06-21-2016
-- Description	: Insert/update dbo.RegionMaster
-- Parameters	: Exec [usp_IU_RegionMaster] 1,'WEST'
						
-- =============================================
-- Parameters for RegionMaster Table   
 @RegionID int =0 
,@RegionName varchar(50) = '""'

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.RegionMaster  Table    ---- */
			IF( @RegionID=0 OR
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.RegionMaster WITH(NOLOCK)
						WHERE RegionID = @RegionID
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[RegionMaster]
							 ([RegionName])
						 VALUES(
							RTRIM(LTRIM( @RegionName))
							 )
						
						SET @ID = IDENT_CURRENT('RegionMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[RegionMaster]
							   SET RegionName = RTRIM(LTRIM( @RegionName))
									
							 WHERE RegionID= @RegionID
							 
							 SET @ID = @RegionID
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

