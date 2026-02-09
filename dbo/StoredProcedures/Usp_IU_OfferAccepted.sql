
CREATE PROCEDURE [Usp_IU_OfferAccepted]
--================================================
--	Author		: Nehal
--	Created On	: 01/06/2015
--	Description	: [Usp_IU_OfferAccepted]
/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_OfferAccepted]
				//Will provide you param soon		
*/
--================================================		
		@OfferAcceptedID int = 0
		,@OfferAcceptedStartDate Datetime = NULL -- Check for null as it is NOT NULL in DB
		,@OfferAcceptedEndDate Datetime = NULL
		,@BillRateFromClient numeric(9,2) = 0
		,@PayRateToCandidate numeric(9,2) = 0
		,@PayRateTypeID int = 0
		,@HiringStatusID int = 0
		,@ContractTypeID int = 0
		,@Comment varchar(2000) = NULL
		,@CreatedOrModifiedBy INT = NULL


		--Offer Accepted Per Diem		
		,@PerDiemAmount numeric(9,2) = NULL
		,@UserID                 INT           = 0
	     ,@SelectionID            INT           = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		DECLARE @OfferAcceptedTXNID INT =0
		DECLARE @CandidateID INT =0
		DECLARE @EmploymentMasterID INT=0
		DECLARE @IsEmployee BIT=0
		DECLARE @EmploymentOATXNID INT = 0
		DECLARE @ClientID INT = 0
		
		---------- Remove SET Statement when Approval by nikita. Commented on 28/06/2016 
		SET @CreatedOrModifiedBy = @UserID
		
		SET NOCOUNT ON
			DECLARE @ID INT
			DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
             EXEC [dbo].[Usp_IU_MultipleSelection]
                  0,
                  7, -- Offer Accepted Action Id
                  @UserID,
                  @SelectionID,
			   0,
                  @MultipleSelectionID OUTPUT;

			IF NOT EXISTS(SELECT 1 
							FROM OfferAcceptedTXN WITH(NOLOCK) 
							WHERE MultipleSelectionID=@MultipleSelectionID)
				BEGIN
					IF(NOT EXISTS (SELECT 1 FROM dbo.OfferAcceptedMaster WITH(NOLOCK) WHERE OfferAcceptedID = @OfferAcceptedID)) 
						BEGIN
							IF(@OfferAcceptedStartDate IS NOT NULL)
								BEGIN
									INSERT INTO [dbo].OfferAcceptedMaster
									(
										OfferAcceptedStartDate,
										OfferAcceptedEndDate,
										BillRateFromClient,
										PayRateToCandidate,
										PayRateTypeID,
										HiringStatusID,
										ContractTypeID,
										Comment,
										CreatedBy,
										CreatedDate,
										ModifiedBy,
										ModifiedDate
									)
									VALUES
									(
										@OfferAcceptedStartDate,
										@OfferAcceptedEndDate,
										@BillRateFromClient,
										@PayRateToCandidate,
										@PayRateTypeID,
										@HiringStatusID,
										@ContractTypeID,
										@Comment,
										@CreatedOrModifiedBy,
										GETDATE(),
										@CreatedOrModifiedBy,
										GETDATE()
									)
									SET @ID = IDENT_CURRENT('OfferAcceptedMaster')
									IF(@ID <> 0)
										BEGIN
											INSERT INTO [dbo].OfferAcceptedTXN
											(
												MultipleSelectionID,
												OfferAcceptedID
											)
											VALUES
											(
												@MultipleSelectionID,
												@ID
											)									
											SET @OfferAcceptedTXNID = IDENT_CURRENT('OfferAcceptedTXN')									
										END
								END
						END
				END
			ELSE
				BEGIN
					SELECT @OfferAcceptedID = OfferAcceptedID
					FROM OfferAcceptedTXN WITH(NOLOCK) 
					WHERE MultipleSelectionID=@MultipleSelectionID			

						UPDATE [dbo].OfferAcceptedMaster
							SET	
								OfferAcceptedStartDate = @OfferAcceptedStartDate,
								OfferAcceptedEndDate = @OfferAcceptedEndDate,
								BillRateFromClient = @BillRateFromClient,
								PayRateToCandidate = @PayRateToCandidate,
								PayRateTypeID = @PayRateTypeID,
								HiringStatusID = @HiringStatusID,
								ContractTypeID = @ContractTypeID,
								Comment = @Comment,
								ModifiedBy = @CreatedOrModifiedBy,
								ModifiedDate = GETDATE()
							WHERE OfferAcceptedID = @OfferAcceptedID
						SET @ID = @OfferAcceptedID
				END

				IF(@ID <> 0)
					BEGIN
						--FOR EMPLOYMENTMASTER 
						SELECT @OfferAcceptedTXNID=OAT.OfferAcceptedTXNID 
						FROM OfferAcceptedTXN OAT WITH (NOLOCK)
						WHERE OAT.OfferAcceptedID=@ID

						SELECT @CandidateID=SS.CandidateID,
								@ClientID = (SELECT CLIENTID 
												FROM RequirementMaster RM  WITH(NOLOCK) 
												WHERE RM.RequirementID = SS.RequirementID)
						FROM Selection SS WITH (NOLOCK)
							INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=SS.SelectionID
						WHERE MS.MultipleSelectionID=@MultipleSelectionID
									
						SELECT  @EmploymentMasterID=EmploymentMasterID 
						FROM EmploymentMaster EM WITH(NOLOCK)
						WHERE EM.CandidateID=@CandidateID

						IF(@HiringStatusID=2)
							BEGIN
								SET @IsEmployee=1
							END

						IF(@EmploymentMasterID=0)
							BEGIN
								INSERT INTO [dbo].EmploymentMaster
								(
								CandidateID,
								QB_Employee_Id,
								EmployeeName,
								PayrollConsultantName
								)  
								VALUES 
								(
								@CandidateID,
								NULL,
								(   SELECT 
									   CONCAT(
										  REPLACE(LTRIM(RTRIM(UPPER(CM.LastName))),CHAR(160),''),
											 ', ', 
												REPLACE(LTRIM(RTRIM(UPPER(CM.FirstName))),CHAR(160),'')  
											) 
								     FROM CandidateMaster CM WITH(NOLOCK)	WHERE  CM.CandidateID = @CandidateID
								)
								,(   SELECT 
									   CONCAT(
										  REPLACE(LTRIM(RTRIM(UPPER(CM.LastName))),CHAR(160),''),
											 ', ', 
												REPLACE(LTRIM(RTRIM(UPPER(CM.FirstName))),CHAR(160),'')  
											) 
								     FROM CandidateMaster CM WITH(NOLOCK)	WHERE  CM.CandidateID = @CandidateID
								)
								) 
								SET @EmploymentMasterID=IDENT_CURRENT('EmploymentMaster')
							END

						IF(NOT EXISTS(SELECT 1 
										FROM dbo.EmploymentOfferAcceptedTXN WITH(NOLOCK) 
										WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID)) 
							BEGIN   ------------  Insert 
								INSERT INTO [dbo].EmploymentOfferAcceptedTXN
								(
								EmploymentMasterID,
								OfferAcceptedTXNID,
								IsEmployee
								)  
								VALUES 
								(
								@EmploymentMasterID,
								@OfferAcceptedTXNID,
								@IsEmployee
								) 
								SET @EmploymentOATXNID = IDENT_CURRENT('EmploymentOfferAcceptedTXN')
							END
						ELSE 
							BEGIN	 ------------  Update 	
								UPDATE [dbo].EmploymentOfferAcceptedTXN 
									SET EmploymentMasterID = @EmploymentMasterID
										,OfferAcceptedTXNID = @OfferAcceptedTXNID
										,IsEmployee = @IsEmployee
									WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID

								SELECT @EmploymentOATXNID = EmploymentOATXNID 
								FROM [dbo].EmploymentOfferAcceptedTXN 							
								WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID											
							END

							-------------Add Billrate In CandidateEffectiveBillRate Table For Source Pros Finance -------Added By Shailesh Desai
						  IF(@HiringStatusID=2)
							BEGIN
								IF  @EmploymentMasterID IS NOT NULL AND @EmploymentMasterID > 0 
											BEGIN 
												IF ( NOT EXISTS ( SELECT 1 FROM CandidateEffectiveBillRate WITH (NOLOCK)
														WHERE  EmploymentMasterID = @EmploymentMasterID AND EmploymentOATXNID = @EmploymentOATXNID AND QBTPayRollTypeID = 9
														))
													BEGIN
													   Declare @FinanceClientID int = 0
													   
													   SET @FinanceClientID = (Select top 1 FinanceClientID from FinanceSourceProsClientMapping WITH(NOLOCK) Where ClientID = @ClientID)
													   IF @FinanceClientID > 0
														  BEGIN
																 INSERT INTO [dbo].[CandidateEffectiveBillRate]
																		([EmploymentMasterID]
																		,[QBTPayRollTypeID]
																		,[EffectiveBillRate]
																		,[EffectiveDate]
																		,[Notes]
																		,[CreatedBy]
																		,[CreatedDate]
																		,EmploymentOATXNID	
																		,ClientID
																		 )
																   VALUES
																		(@EmploymentMasterID
																		,9
																		,@BillRateFromClient
																		,@OfferAcceptedStartDate
																		,'System Migrated Bill Rate from SP'
																		,@CreatedORModifiedBy
																		,GETDATE()
																		,@EmploymentOATXNID
																		,@FinanceClientID
																		)

															 DECLARE @CandidateEffectiveBillRateID INT = 0

															 SET @CandidateEffectiveBillRateID=IDENT_CURRENT('CandidateEffectiveBillRate')

																INSERT INTO CandidateEffectiveBillRateCommentTxn 
																		  (CandidateEffectiveBillRateID,
																		  EffectiveBillRate,
																		  EffectiveDate,
																		  Notes,
																		  CreatedBy,
																		  CreatedDate)
															    Select @CandidateEffectiveBillRateID,
																    @BillRateFromClient,
																    @OfferAcceptedStartDate,
																    'System Migrated Bill Rate from SP',
																    @CreatedORModifiedBy,
																    GETDATE()
	   													END
													END
									   
											 END	

								END
							-------------------- Add Billrate In CandidateEffectiveBillRate --------------------

	-------------------------Set Project Status ID Current when moves in HIRED 
						IF(@IsEmployee=1)
							BEGIN
								IF(NOT EXISTS(SELECT 1 
										FROM EmploymentProjectStatusDetail WITH(NOLOCK) 
										WHERE EmploymentOATXNID = @EmploymentOATXNID)) 
									BEGIN
										INSERT INTO [dbo].[EmploymentProjectStatusDetail]
											([EmploymentProjectStatusMasterID]
											,[EmploymentOATXNID])
										VALUES
											(1 -- SET CURRENT PROJECT 
											,@EmploymentOATXNID
											)
									END
							 
							END  
	--===============================================================================
						IF(NOT EXISTS(SELECT 1 
										FROM [dbo].OfferAcceptedPerDiem WITH(NOLOCK) 
										WHERE OfferAcceptedID = @OfferAcceptedID)) 											
							BEGIN								
								IF (@PerDiemAmount IS NOT NULL)
									BEGIN
										INSERT INTO [dbo].OfferAcceptedPerDiem
										(
										OfferAcceptedID,
										PerDiemAmount
										)
										VALUES
										(
										@ID,
										@PerDiemAmount
										)
									END								
							END	
						ELSE
							BEGIN
								UPDATE [dbo].OfferAcceptedPerDiem
									SET OfferAcceptedID = @ID,
										PerDiemAmount = @PerDiemAmount
									WHERE OfferAcceptedID = @OfferAcceptedID
							END
					END
			

			EXEC [dbo].[Usp_IU_SingleSelection]
                  7, -- Offer Accepted Action Id
                  @SelectionID;
             SELECT @EmploymentOATXNID AS EmploymentOATXNID, @ID As OfferAcceptedID, @ClientID As ClientID
             COMMIT TRAN;
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		ROLLBACK TRAN
	END CATCH;
END

GO

