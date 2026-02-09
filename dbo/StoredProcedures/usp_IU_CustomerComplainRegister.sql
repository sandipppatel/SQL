
CREATE PROCEDURE [usp_IU_CustomerComplainRegister]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 13-10-2016
-- Description	: Insert or update CustomerComplainRegister for individual 
-- Parameters	: Exec [usp_IU_CustomerComplainRegister] 
-- =============================================
	@CustomerComplainRegisterID int = 0 ,
	@ClientID int = 0,
	@Complain varchar(max) = '',
	@ComplainDate datetime = GETDATE,
	@CustomerComplainActionDetailID int = 0 ,
	@RootCauseAnalysis varchar(max) = '',
	@CorrectiveAction varchar(max) = '',
	@DateOfCorrectiveAction Datetime  = null,
	@PreventativeAction varchar(max)  = '',	
	@DateOfPreventativeAction Datetime  = null,
	@CustomerComplainStatusID int = 0,
	@CreatedOrModifiedBy INT = 0,
	@DepartmentType INT = 0,
	@CategoryType INT = 0,
	@ValueType INT = 0,
	@ProbabilityType INT = 0,
	@ImpactType INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0;
			IF ( NOT EXISTS (
						SELECT 1
						FROM CustomerComplainRegister WITH (NOLOCK)
						WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID
						)
					)
			BEGIN
						INSERT INTO [dbo].[CustomerComplainRegister]
									([ClientID]
									,[Complain]
									,[ComplainDate]
									,[CreatedBy]
									,[CreatedDate]
									,DepartmentType
									,CategoryType
									,ValueType
									,ProbabilityType
									,ImpactType
								   )
							 VALUES
								   (
									@ClientID
									,@Complain
									,@ComplainDate
									,@CreatedOrModifiedBy
									,GETDATE()
									,@DepartmentType
									,@CategoryType
									,@ValueType
									,@ProbabilityType
									,@ImpactType
									)

				SET @ID = IDENT_CURRENT('CustomerComplainRegister')

				IF @ID > 0 AND @ID IS NOT NULL
					BEGIN
						INSERT INTO [dbo].[CustomerComplainActionDetail]
									   ([CustomerComplainRegisterID]
									   ,[RootCauseAnalysis]
									   ,[CorrectiveAction]
									   ,[DateOfCorrectiveAction]
									   ,[PreventativeAction]
									   ,[DateOfPreventativeAction]
									   ,[CustomerComplainStatusID]
									   ,[CreatedBy]
									   ,[CreatedDate])
								 VALUES
									   (@ID
									   ,@RootCauseAnalysis
									   ,@CorrectiveAction
									   ,@DateOfCorrectiveAction
									   ,@PreventativeAction
									   ,@DateOfPreventativeAction
									   ,@CustomerComplainStatusID
									   ,@CreatedOrModifiedBy
									   ,GETDATE())

					END  


			END
			ELSE
			BEGIN

				UPDATE [dbo].[CustomerComplainRegister]
					SET 
						ClientID = @ClientID,
						Complain = @Complain,
						ComplainDate = @ComplainDate,
						ModifiedBy = @CreatedOrModifiedBy,
						ModifiedDate  = GETDATE(),
						DepartmentType = @DepartmentType,
						CategoryType = @CategoryType,
						ValueType = @ValueType,
						ProbabilityType = @ProbabilityType,
						ImpactType = @ImpactType
					WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID 

			 
				IF ( EXISTS (
						SELECT 1
						FROM CustomerComplainActionDetail WITH (NOLOCK)
						WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID and CustomerComplainActionDetailID = @CustomerComplainActionDetailID
						)
					)
					BEGIN

						UPDATE [dbo].[CustomerComplainActionDetail]
						   SET [RootCauseAnalysis] = @RootCauseAnalysis
							  ,[CorrectiveAction] = @CorrectiveAction
							  ,[DateOfCorrectiveAction] = @DateOfCorrectiveAction
							  ,[PreventativeAction] = @PreventativeAction
							  ,[DateOfPreventativeAction] = @DateOfPreventativeAction
							  ,[CustomerComplainStatusID] = @CustomerComplainStatusID
							  ,[ModifiedBy] = @CreatedOrModifiedBy
							  ,[ModifiedDate] = GETDATE()
						 WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID and CustomerComplainActionDetailID = @CustomerComplainActionDetailID
 
					END

			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

