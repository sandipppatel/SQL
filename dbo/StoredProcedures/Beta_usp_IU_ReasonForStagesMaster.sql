


CREATE PROCEDURE [Beta_usp_IU_ReasonForStagesMaster]
-- =============================================
-- Author		:HARESH KYADA 
-- Create date	: 16-08-2019
-- Description	: Insert/update dbo.ReasonForStagesMaster
-- Parameters	: Exec [Beta_usp_IU_ReasonForStagesMaster] 1,'WEST'
						
-- =============================================
-- Parameters for RegionMaster Table   
 @ReasonID INT =0 
,@ReasonText VARCHAR(250) = '""'
,@ActionID INT=0
,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
			SET NOCOUNT ON;
			DECLARE @ID INT
			IF @ActionID=0
				BEGIN
					SET @ActionID=NULL
				END
			IF( @ReasonID=0)
				BEGIN   ------------  Insert 
						INSERT INTO ReasonForStagesMaster
							 (ReasonText,ActionID,CompanyID)
						 VALUES(
							RTRIM(LTRIM(@ReasonText)),@ActionID,@CompanyID 
							 )
						
						SET @ID = IDENT_CURRENT('ReasonForStagesMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE ReasonForStagesMaster
							   SET ReasonText = RTRIM(LTRIM(@ReasonText))
									,ActionID=@ActionID									
							 WHERE ReasonID= @ReasonID
							 
							 SET @ID = @ReasonID
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

