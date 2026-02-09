

CREATE PROCEDURE [Beta_usp_IU_EmployeeSunshineActDetails]
	-- =============================================
	-- Author		: SwetaRana
	-- Create date	: 30-01-2019
	-- Description	: Insert/Update Employee Sunshine Act details
	--Parameters	: Exec [usp_IU_Schedule] 1
	-- =============================================
	@SunshineActID INT = 0,
	@CandidateID INT=0,
	@ProviderName VARCHAR(200)=NULL,
	@Address VARCHAR(200)=NULL,
	@City VARCHAR(100)=NULL,
	@State VARCHAR(100)=NULL,
	@ZipCode VARCHAR(15)=NULL,
	@Credenatials VARCHAR(500)=NULL,
	@PayeeName VARCHAR(200)=NULL,
	@FederalTaxID VARCHAR(20)=NULL,
	@CheckNumber VARCHAR(20)=NULL,
	@PaymentDate  DATETIME=NULL,
	@PaymentAmount decimal(9,2)=0,
	@EventTransaction VARCHAR(2000)=NULL,
	@SelectionID INT=0,
	@CreatedOrModifiedBy INT=0,
	@ClientAccountTypeID INT=0,
	@CompanyID TINYINT=1
	AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@SunshineActID=0 OR @SunshineActID IS NULL)
			BEGIN
			INSERT INTO [dbo].[EmploymentSunshineAct]
						([CandidateID]
					   ,[ProviderName]
					   ,[Address]
					   ,[City]
					   ,[State]
					   ,[ZipCode]
					   ,[Credential]
					   ,[PayeeName]
					   ,[FedralTaxID]
					   ,[CheckNumber]
					   ,[PaymentDate]
					   ,[PaymentAmount]
					   ,[EventDetails]
					   ,[CreatedBy]
					   ,[CreatedDate]
					   ,[ModifiedBy]
					   ,[ModifiedDate]
					   ,[CompanyID])
				 VALUES
					   (@CandidateID
					   ,@ProviderName
					   ,@Address
					   ,@City 
					   ,@State 
					   ,@ZipCode 
					   ,@Credenatials 
					   ,@PayeeName 
					   ,@FederalTaxID 
					   ,@CheckNumber 
					   ,@PaymentDate  
					   ,@PaymentAmount
					   ,@EventTransaction 
					   ,@CreatedOrModifiedBy
					   ,GETDATE()
					   ,@CreatedOrModifiedBy
					   ,GETDATE()
					   ,@CompanyID
					   )
					   SET @ID = IDENT_CURRENT('EmploymentSunshineAct')
					EXEC Beta_usp_Get_Sunshine_Notification_User @SelectionID,@CandidateID,@CompanyID,@CreatedOrModifiedBy,@ID,@ClientAccountTypeID

					DECLARE @SunshineFlag INT=0
					SET @SunshineFlag= 22--(SELECT FlagID FROM FlagMaster WITH(NOLOCK) WHERE FlagName='SunshineAct Applicable')
					INSERT INTO CandidateFlag(CandidateID,FlagID,Comment,UserId,CreatedDate,CompanyID)VALUES(@CandidateID,@SunshineFlag,'SunshineAct Applicable',@CreatedOrModifiedBy,GETDATE(),@CompanyID)
				
			END
			ELSE
			BEGIN
				IF EXISTS(SELECT 1 from EmploymentSunshineAct WITH (NOLOCK) where SunshineActID=@SunshineActID AND CompanyID=@CompanyID)				
					UPDATE [dbo].[EmploymentSunshineAct]
					   SET 
						  [ProviderName] = @ProviderName
						  ,[Address] =@Address
						  ,[City] = @City
						  ,[State]=@State
						  ,[ZipCode]=@ZipCode
						  ,[Credential] = @Credenatials
						  ,[PayeeName] = @PayeeName
						  ,[FedralTaxID] = @FederalTaxID
						  ,[CheckNumber] = @CheckNumber
						  ,[PaymentDate] = @PaymentDate
						  ,[PaymentAmount] = @PaymentAmount
						  ,[EventDetails] = @EventTransaction
						  ,[ModifiedBy] = @CreatedOrModifiedBy
						  ,[ModifiedDate] = GETDATE()
					WHERE SunshineActID=@SunshineActID
					AND CompanyID=@CompanyID

					SET @ID =  @SunshineActID;
				
			END
			SELECT @ID
		END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

