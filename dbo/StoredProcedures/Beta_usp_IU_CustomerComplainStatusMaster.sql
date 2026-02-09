


CREATE PROCEDURE [Beta_usp_IU_CustomerComplainStatusMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 08/09/2017
-- Description	: Insert/update dbo.CustomerComplainStatusMaster
-- Parameters	: Exec [usp_IU_CustomerComplainStatusMaster] 1, 'test' 
						/*Parameters will pass soon*/
-- Select * from CustomerComplainStatusMaster					
-- =============================================
-- Parameters for CustomerComplainStatusMaster Table   
 @CustomerComplainStatusID int =0 
,@CustomerComplainStatusText varchar(50) = NULL
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.CustomerComplainStatusMaster  Table    ---- */
			IF( @CustomerComplainStatusID=0 OR
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.CustomerComplainStatusMaster WITH(NOLOCK)
						WHERE CustomerComplainStatusID = @CustomerComplainStatusID
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[CustomerComplainStatusMaster]
							 ([CustomerComplainStatusText],CompanyID)
						 VALUES( RTRIM(LTRIM(@CustomerComplainStatusText)),@CompanyID)
						
						SET @ID = IDENT_CURRENT('CustomerComplainStatusMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[CustomerComplainStatusMaster]
							   SET CustomerComplainStatusText =  RTRIM(LTRIM(@CustomerComplainStatusText))
							   ,CompanyID=@CompanyID
							 WHERE CustomerComplainStatusID= @CustomerComplainStatusID
							 
							 SET @ID = @CustomerComplainStatusID
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

