CREATE PROCEDURE [Beta_usp_IU_Employment_ExtensionDetails]
-- =============================================
-- Author		:  Sweta Rana
-- Create date	:  18 April 2023
-- Description	: Insert Employment extension details for individual Employee
-- Parameters	: Exec [Beta_usp_IU_Employment_ExtensionDetails] 
--================================================
    @EmploymentExtensionID INT  = 0,
    @EmploymentOATXNID  INT  = 0 ,
	@ExtensionReceivedDate DATETIME = NULL,
	@ExtensionStartDate DATETIME = NULL,
	@ExtensionEndDate DATETIME = NULL,
	@NewBillRate numeric(9,2)=0.0,
	@NewBillRateTypeID INT=0,
	@NewPayRate numeric(9,2)=0.0,
	@NewPayRateTypeID INT=0, 
	@HikePercentage numeric(5,2)=0,   
	@Notes Varchar(MAX)=NULL,
	@CreatedOrModifiedBy INT=0,
	@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT = 0	
			
			IF (@EmploymentExtensionID = 0 OR 
			NOT EXISTS (SELECT 1 FROM EmploymentExtensionDetails WITH(NOLOCK) 
						WHERE EmploymentExtensionID = @EmploymentExtensionID 
							AND CompanyID=@CompanyID
			))
			BEGIN
				INSERT INTO EmploymentExtensionDetails 
			   ([EmploymentOATxnID]
			   ,[ExtensionReceivedDate]
			   ,[ExtensionStartDate]
			   ,[ExtensionEndDate]
			   ,[NewBillRate]
			   ,[NewBillRateTypeID]
			   ,[NewPayRate]
			   ,[NewPayRateTypeID]
			   ,[HikePercentage]
			   ,[Notes]
			   ,[CreatedOrModifiedBy]
			   ,[CreatedOrModifiedDate]
			   ,[CompanyID])
				VALUES
				(@EmploymentOATxnID,
				@ExtensionReceivedDate,
				@ExtensionStartDate ,
				@ExtensionEndDate ,
				@NewBillRate ,
				@NewBillRateTypeID ,
				@NewPayRate ,
				@NewPayRateTypeID , 
				@HikePercentage,  
				@Notes ,
				@CreatedOrModifiedBy ,
				GETDATE(),
				@CompanyID)
				SET @ID = IDENT_CURRENT('EmploymentExtensionDetails')				
			END	
		ELSE
			BEGIN				
				UPDATE [dbo].[EmploymentExtensionDetails]  
		   SET [EmploymentOATxnID] = @EmploymentOATxnID
			  ,[ExtensionReceivedDate] = @ExtensionReceivedDate
			  ,[ExtensionStartDate] = @ExtensionStartDate
			  ,[ExtensionEndDate] = @ExtensionEndDate
			  ,[NewBillRate] = @NewBillRate
			  ,[NewBillRateTypeID] = @NewBillRateTypeID
			  ,[NewPayRate] = @NewPayRate
			  ,[NewPayRateTypeID] = @NewPayRateTypeID
			  ,[HikePercentage] = @HikePercentage
			  ,[Notes] = @Notes
			  ,[CreatedOrModifiedBy] = @CreatedOrModifiedBy
			  ,[CreatedOrModifiedDate] = GETDATE()
			  ,[CompanyID] = @CompanyID
				WHERE EmploymentExtensionID = @EmploymentExtensionID 
					AND CompanyID=@CompanyID
				SET @ID = @EmploymentExtensionID
			END			 
			 

				
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		--SELECT 0;
	END CATCH;
END

GO

