CREATE PROCEDURE [Beta_usp_IU_HardwareRequestTxn]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 23-12-2021
	-- Description	: Insert/update HardwareRequestTxn	
-- =============================================
-- Add the parameters for the stored procedure here		
	@SelectionID INT=0
	,@DepartmentToPurchase VARCHAR(100)= NULL
	,@TypeOfComputer VARCHAR(200)=null
	,@SoftwareToInstall VARCHAR(200)=null
	,@ReasonForRequest VARCHAR(200)=null
	,@SubmittedDate DATETIME=NULL
	,@RequestedDate datetime=NULL	
	,@IsActive BIT=0 
	,@RequesetStatus int= 1
	,@CreatedByOrModifiedBy INT=0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	
		IF(@SelectionID<>0)
			BEGIN
					IF( NOT EXISTS(SELECT 1 FROM HardwareRequestTxn WITH(NOLOCK) WHERE SelectionID = @SelectionID AND CompanyID=@CompanyID))
						BEGIN	
							INSERT INTO [dbo].[HardwareRequestTxn](SelectionID,DepartmentToPurchase,TypeOfComputer,SoftwareToInstall,ReasonForRequest,
								SubmittedDate,RequestedDate,CreatedBy,CompanyID,IsActive,RequesetStatus,CreatedDate)	
							VALUES(@SelectionID,@DepartmentToPurchase,@TypeOfComputer,@SoftwareToInstall,@ReasonForRequest,
								@SubmittedDate,@RequestedDate,@CreatedByOrModifiedBy,@CompanyID,@IsActive,@RequesetStatus,GETDATE())
						END
					ELSE
						BEGIN
							UPDATE [dbo].[HardwareRequestTxn]
							SET SelectionID=@SelectionID
								,DepartmentToPurchase=@DepartmentToPurchase
								,TypeOfComputer=@TypeOfComputer
								,SoftwareToInstall=@SoftwareToInstall
								,ReasonForRequest=@ReasonForRequest
								,SubmittedDate=@SubmittedDate
								,RequestedDate=@RequestedDate
								,IsActive=@IsActive
								,RequesetStatus=@RequesetStatus
								,ModifiedBy=@CreatedByOrModifiedBy
								,ModifiedDate=GETDATE()
							WHERE SelectionID=@SelectionID AND CompanyID=@CompanyID
						END
			END						
		
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

