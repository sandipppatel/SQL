



CREATE PROCEDURE [Beta_usp_IU_LeaveTypeMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert/update dbo.LeaveTypeMaster
-- Parameters	: Exec [usp_IU_LeaveTypeMaster] 1, 'Test'
-- =============================================
-- Parameters for LeaveTypeMaster   table
 @LeaveTypeID int =0 
,@LeaveTypeText varchar(50) = ''
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.LeaveTypeMaster Table    ---- */
			IF( 
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.LeaveTypeMaster WITH(NOLOCK)
						WHERE LeaveTypeID = @LeaveTypeID
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].LeaveTypeMaster
							 (LeaveTypeText,CompanyID )					 
						 VALUES( @LeaveTypeText,@CompanyID )
						
						SET @ID = IDENT_CURRENT('LeaveTypeMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[LeaveTypeMaster]
								SET LeaveTypeText =  @LeaveTypeText
									,CompanyID=@CompanyID
							 WHERE LeaveTypeID= @LeaveTypeID
							 
							 SET @ID = @LeaveTypeID
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

