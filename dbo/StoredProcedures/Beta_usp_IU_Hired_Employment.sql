CREATE PROCEDURE [Beta_usp_IU_Hired_Employment] 
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/24/2019
-- Description	: insert employment details
-- Parameters	: Exec [Beta_usp_IU_Hired_Employment] 1					
-- =============================================
 
@AccountManagerID INT =0
,@CandidateID INT=0 
,@RequirementID INT =0
,@OfferAcceptedID INT=0
,@EmploymentOATXNID	INT=0
,@VendorID INT=0 

-- Parameters for EmploymentProjectStatusDetail Table
,@EmploymentProjectStatusMasterID INT =NULL
,@ProjectStatusComment VARCHAR(1000) = NULL
,@ProjectStatusDate DATETIME = NULL

,@StartDate DATETIME=NULL
,@EndDate DATETIME = NULL
,@GenderID INT=0
,@HumanRaceID INT=0
,@IsEligibleForOT BIT=0
,@IsBenefitsOffered BIT=0

,@VisaID INT=0 
,@VisaExpiryDate VARCHAR(20)= NULL
,@VisaNote VARCHAR(500)= NULL


-- Parameters for EmploymentDetail Table
,@ConsultantWorkLocation VARCHAR(200)=NULL
,@ConsultantWorkLocationAddress2 VARCHAR(200)=NULL
,@ConsultantWorkZipcode VARCHAR(20)=NULL
,@ConsultantWorkZipcodeID INT=0
,@ConsultantWorkEmail VARCHAR(255)=NULL
,@ConsultantWorkPhone VARCHAR(20)=NULL
,@ConsultantWorkFax  VARCHAR(20)=NULL

,@BillRate NUMERIC(18,2)=0
,@PayRate NUMERIC(18,2)=0
,@PayRateTypeID INT=0
,@CtoCPayRate NUMERIC(18,2)=0
,@VendorPay NUMERIC(18,2)=NULL
,@PerDiemAmount NUMERIC(18,2)=NULL

-- Parameters for dbo.EmploymentSupervisorDetail Table
,@SupervisorName VARCHAR(100) = NULL
,@SupervisorEmail VARCHAR(255)= NULL
,@SupervisorWorkPhone VARCHAR(20)=NULL
,@SupervisorFax VARCHAR(20)=NULL
,@SupervisorLocation VARCHAR(200)=NULL
,@SupervisorLocationAddress2 VARCHAR(200)=NULL
,@SupervisorZIPCode VARCHAR(20)=NULL
,@SupervisorZIPCodeID INT=0

-- Parameters for dbo.EmploymentWorkersCompORLiabilityIns Table
,@IsWCorLIChecked BIT=0
,@WorkersCompensationExpiry DATETIME=NULL
,@LiabilityInsuranceExpiry DATETIME=NULL

,@UserID INT=0
,@CompanyID TINYINT=0 
,@ShiftPreference	INT	 = 0 
,@EmploymentType	INT	 = 0
,@IsExtensionReceived BIT =0 -- Added By Kruti
,@ExtensionReceivedOn DATETIME = NULL -- Added By Kruti

-- Parameters for dbo.EmploymentWorkersCompORLiabilityInsDocument Table
,@DocumentATTACH EmailToCandidateAttachmentType READONLY	
	
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;

	IF @SupervisorWorkPhone  IS NOT NULL
		BEGIN
			SET @SupervisorWorkPhone=REPLACE(@SupervisorWorkPhone,'-','')
		END
	IF @SupervisorFax IS NOT  NULL
		BEGIN
			SET @SupervisorFax=REPLACE(@SupervisorFax,'-','')
		END
	IF @ConsultantWorkPhone IS NOT  NULL
		BEGIN
			SET @ConsultantWorkPhone=REPLACE(@ConsultantWorkPhone,'-','')
		END
	IF @ConsultantWorkFax IS NOT  NULL
		BEGIN
			SET @ConsultantWorkFax=REPLACE(@ConsultantWorkFax,'-','')
		END
	
	
	IF (@RequirementID<>0)
		BEGIN
			UPDATE RequirementUserTxn SET AccountManager=@AccountManagerID WHERE RequirementID=@RequirementID
		END	 

	IF (EXISTS(Select 1 from vw_HiredCandidateList Vw WITH(NOLOCK) WHERE VW.CandidateID = @CandidateID))
		BEGIN
			INSERT INTO HiredCandidateLog(CandidateID,VisaID,VisaNote,VisaExpiryDate,FromTab,CreatedBy,CreatedDate)
			Values(@CandidateID,@VisaID,@VisaNote,@VisaExpiryDate,'Hired Date BirthDate',@UserID,GETDATE())
		END

	IF (@EmploymentOATXNID<>0)
		BEGIN
		/* ----- Insert into dbo.EmploymentEnd Table    ---- */
			DECLARE @OldEndDate as datetime=null
			SELECT TOP 1 @OldEndDate =ED.EmploymentExpectedEndDate 
				FROM EmploymentEnd ED WITH(NOLOCK) 
				WHERE ED.EmploymentOATXNID=@EmploymentOATXNID
					AND ED.CompanyID=@CompanyID
				ORDER BY ED.ModifiedDate DESC

			IF (DATEDIFF(day, @OldEndDate, @EndDate)<>0  or DATEDIFF(day, @OldEndDate, @EndDate) is null )
				BEGIN
					INSERT INTO [dbo].[EmploymentEnd]([EmploymentOATXNID],[EmploymentExpectedEndDate],[ModifiedDate],[UserID],[CompanyID])
					VALUES(@EmploymentOATXNID,@EndDate ,GETDATE(),@UserID,@CompanyID)

					--Added By Shailesh Desai for Update Insurance Plan Date When Change Employment End Date.
					Declare @SelectionID INT = 0,@CandidatePlanTxnID INT = 0
					SET @SelectionID = (Select SelectionID from Selection Where CandidateID = @CandidateID AND RequirementID = @RequirementID)

					SET @CandidatePlanTxnID = (Select TOP 1 CandidatePlanTxnID from CandidatePlanTxn Where CandidateID = @CandidateID AND SelectionID = @SelectionID Order by CreatedDate DESC)
					
					IF(@CandidatePlanTxnID > 0)
						BEGIN
							Update CandidatePlanActive 
							SET EndDate = @EndDate
							WHERE CandidatePlanTxnID = @CandidatePlanTxnID
						END					
				END

			
			/* ----- Insert into Employment Table    ---- */
			IF(NOT EXISTS (SELECT 1 FROM dbo.[Employment] WITH (NOLOCK) 
				WHERE  EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID)) 
				BEGIN   ------------  Insert 
					INSERT INTO [dbo].[Employment]
						([EmploymentOATXNID]
						,[EmploymentStartDate]
						,[IsEligibleForOT]
						,[IsBenefitsOffered]
						,[GenderID]
						,[HumanRaceID]
						,[PayRate]
						,[BillRate]
						,[CtoCPayRate]
						,[PayRateTypeID]
						,[CreatedBy]
						,[CreatedDate]
						,ModifiedBy
						,ModifiedDate
						,CompanyID
						,ShiftPreference
						,EmploymentType
						,IsExtensionReceived-- Added By Kruti
						,ExtensionReceivedOn-- Added By Kruti
						)
					VALUES
						(@EmploymentOATXNID, 
						@StartDate,
						@IsEligibleForOT, 
						@IsBenefitsOffered,
						@GenderID, 
						@HumanRaceID,
						@PayRate, 
						@BillRate,
						@CtoCPayRate,
						@PayRateTypeID, 
						@UserID, 
						getdate()
						,@UserID
						,GETDATE()
						,@CompanyID
						,@ShiftPreference
						,@EmploymentType
						,@IsExtensionReceived-- Added By Kruti
						,@ExtensionReceivedOn-- Added By Kruti
						)
				END
			ELSE
				BEGIN
					UPDATE [dbo].[Employment]
						SET [EmploymentStartDate] = @StartDate
							  ,[IsEligibleForOT] = @IsEligibleForOT
							  ,[IsBenefitsOffered] = @IsBenefitsOffered
							  ,[GenderID] = @GenderID
							  ,[HumanRaceID] = @HumanRaceID
							  ,[PayRate] = @PayRate
							  ,[BillRate] = @BillRate
							  ,[CtoCPayRate] = @CtoCPayRate
							  ,[PayRateTypeID] = @PayRateTypeID
							  ,[ModifiedBy] = @UserID
							  ,[ModifiedDate] = GETDATE()
							  ,ShiftPreference = @ShiftPreference
							  ,EmploymentType=@EmploymentType
							  ,IsExtensionReceived=@IsExtensionReceived -- Added By Kruti
							  ,ExtensionReceivedOn = @ExtensionReceivedOn -- Added By Kruti
						 WHERE EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
				END
			
			
			-------------------------  All Values are needed. ---------------  				
			/* ----- Insert into EmploymentProjectStatusDetail Table    ---- */
			----===================================================================================================
			IF (@EmploymentProjectStatusMasterID NOT  IN (1,10,11))
				BEGIN
					UPDATE [dbo].EmploymentOfferAcceptedTXN 
						SET IsEmployee = 0
					WHERE EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
				END			
			
			/* ----- Insert into dbo.[EmploymentProjectStatusDetail]  Table    ---- */

			IF(@EmploymentProjectStatusMasterID IS NOT NULL AND @EmploymentProjectStatusMasterID<>0)
				BEGIN
					IF(NOT EXISTS(SELECT 1 FROM dbo.[EmploymentProjectStatusDetail] WITH (NOLOCK) 
							WHERE  EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID)) 
						BEGIN   ------------  Insert 
							INSERT INTO [dbo].[EmploymentProjectStatusDetail]
								([EmploymentProjectStatusMasterID]
								,[EmploymentOATXNID]
								,[ProjectStatusComment]
								,[ProjectStatusDate]
								,[CompanyID])
							VALUES
								(@EmploymentProjectStatusMasterID
								,@EmploymentOATXNID
								,RTRIM(LTRIM(@ProjectStatusComment))
								,@ProjectStatusDate
								,@CompanyID)
						END
					ELSE
						BEGIN
							UPDATE dbo.EmploymentProjectStatusDetail
								SET EmploymentProjectStatusMasterID = @EmploymentProjectStatusMasterID
									,[ProjectStatusComment] = RTRIM(LTRIM(@ProjectStatusComment))
									,[ProjectStatusDate] = @ProjectStatusDate
								WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID

						END	
				END
			----===================================================================================================


			----===================================================================================================
			/* ----- Insert into EmploymentDetail Table    ---- */


			DECLARE @AID int = NULL, @AddressID INT =NULL

			IF ((@ConsultantWorkLocation IS NOT NULL AND @ConsultantWorkLocation <> '')
					 OR (@ConsultantWorkZipcode IS NOT NULL AND @ConsultantWorkZipcode <> ''))
				BEGIN
				
					DECLARE @ConsultantAddressID INT=NULL
					IF(@ConsultantWorkZipcodeID= 0)
						BEGIN		
							SELECT TOP 1 @ConsultantWorkZipcodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK) 
								WHERE  ZIPCode = RTRIM(LTRIM(@ConsultantWorkZipcode)) 		
						END
				
				--SET AddressID for Consultants WORK LOCATION
				
					SELECT @ConsultantAddressID = AddressID  FROM dbo.[EmploymentDetail] WITH (NOLOCK) 
						WHERE  EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
					IF @ConsultantAddressID=0
						BEGIN
							SET @ConsultantAddressID=NULL
						END
					
					IF(@ConsultantWorkZipcodeID>0) 
						BEGIN		
							IF (@ConsultantAddressID IS NULL)
 								BEGIN
									INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)
									VALUES ( RTRIM(LTRIM(@ConsultantWorkLocation)),RTRIM(LTRIM(@ConsultantWorkLocationAddress2)),@ConsultantWorkZipcodeID,@CompanyID) 

									SET @ConsultantAddressID=IDENT_CURRENT('AddressMaster') 							
								END
							ELSE
								BEGIN
									UPDATE [dbo].[AddressMaster] 
										SET Address1 = RTRIM(LTRIM(@ConsultantWorkLocation)) 
											,Address2 = RTRIM(LTRIM(@ConsultantWorkLocationAddress2)) 
											,ZIPCodeID = @ConsultantWorkZipcodeID
											,CompanyID=@CompanyID
										WHERE  AddressID = @ConsultantAddressID AND CompanyID=@CompanyID 					
								END
						END
					ELSE
						BEGIN
							DELETE FROM AddressMaster WHERE AddressID = @AddressID AND CompanyID=@CompanyID
							SET @ConsultantAddressID=NULL
						END
				END

			IF ((@ConsultantWorkEmail IS NOT NULL AND @ConsultantWorkEmail <> '')
					OR(@ConsultantWorkPhone IS NOT NULL AND @ConsultantWorkPhone  <> '')
					OR(@ConsultantWorkFax IS NOT NULL AND @ConsultantWorkFax <> '') 
					OR(@ConsultantAddressID IS NOT NULL AND @ConsultantAddressID <> 0))					 
				BEGIN			   	
					IF(NOT EXISTS(SELECT 1 FROM dbo.[EmploymentDetail] WITH (NOLOCK) 
							WHERE  EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID)) 
						BEGIN   ------------  Insert 
							INSERT INTO [dbo].[EmploymentDetail]
								([EmploymentOATXNID]
								,[WorkEmail]
								,[WorkPhone]
								,[WorkFax]
								,[AddressID]
								,[CompanyID])
							VALUES
								(@EmploymentOATXNID
								,RTRIM(LTRIM(@ConsultantWorkEmail))
								,RTRIM(LTRIM(@ConsultantWorkPhone))
								,RTRIM(LTRIM(@ConsultantWorkFax))
								,@ConsultantAddressID
								,@CompanyID)
						END
					ELSE
						BEGIN    ------------  Update 
							UPDATE [dbo].[EmploymentDetail]
							   SET [WorkEmail] = RTRIM(LTRIM(@ConsultantWorkEmail))
								  ,[WorkPhone] = RTRIM(LTRIM(@ConsultantWorkPhone))
								  ,[WorkFax] = RTRIM(LTRIM(@ConsultantWorkFax))
								  ,[AddressID] = @ConsultantAddressID
							 WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
						END						
				END
			ELSE
				BEGIN
					UPDATE [dbo].[EmploymentDetail]
							   SET [WorkEmail] = RTRIM(LTRIM(@ConsultantWorkEmail))
								  ,[WorkPhone] = RTRIM(LTRIM(@ConsultantWorkPhone))
								  ,[WorkFax] = RTRIM(LTRIM(@ConsultantWorkFax))
								  ,[AddressID] = NULL
							 WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
				END
			
			----===================================================================================================

	 		
			----===================================================================================================	
 			/* ----- Insert into dbo.EmploymentSupervisorDetail  Table    ---- */
			DECLARE @ESD_AddressID INT =NULL
			SELECT @ESD_AddressID = AddressID FROM dbo.EmploymentSupervisorDetail WITH(NOLOCK)
						WHERE EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
			IF @ESD_AddressID=0
				BEGIN
					SET @ESD_AddressID=NULL
				END

			IF ((@SupervisorLocation IS NOT NULL AND @SupervisorLocation <> '')
				 OR (@SupervisorZIPCode IS NOT NULL AND @SupervisorZIPCode <> ''))
				BEGIN
					 IF(@SupervisorZIPCodeID= 0)
						BEGIN		
							SELECT TOP 1 @SupervisorZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK) 
								WHERE  ZIPCode = RTRIM(LTRIM(@SupervisorZIPCode)) 		
						END
					IF (@ESD_AddressID IS NULL AND @SupervisorZIPCodeID>0)
 						BEGIN
							INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)
							VALUES ( RTRIM(LTRIM(@SupervisorLocation)),RTRIM(LTRIM(@SupervisorLocationAddress2)),@SupervisorZIPCodeID,@CompanyID) 
							
							SET @ESD_AddressID=IDENT_CURRENT('AddressMaster') 							
						END
					ELSE
						BEGIN
							UPDATE [dbo].[AddressMaster] 
								SET Address1 = RTRIM(LTRIM(@SupervisorLocation)) 
									,Address2 = RTRIM(LTRIM(@SupervisorLocationAddress2)) 
									,ZIPCodeID = @SupervisorZIPCodeID
							WHERE  AddressID = @ESD_AddressID 
								AND CompanyID=@CompanyID 	
								AND @SupervisorZIPCodeID > 0 				
						END
				END			
			ELSE
				BEGIN
					DELETE FROM AddressMaster WHERE AddressID = @ESD_AddressID AND CompanyID=@CompanyID
					SET @ESD_AddressID = NULL
				END
		 		
			IF ((@SupervisorName IS NOT NULL AND @SupervisorName <> '')
					OR(@SupervisorEmail IS NOT NULL AND @SupervisorEmail  <> '')
					OR(@SupervisorWorkPhone IS NOT NULL AND @SupervisorWorkPhone  <> '') 
					OR(@SupervisorFax IS NOT NULL AND @SupervisorFax  <> ''))
				BEGIN			
					IF(NOT EXISTS(SELECT 1 FROM dbo.EmploymentSupervisorDetail WITH (NOLOCK) 
							WHERE  EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID)) 
						BEGIN   ------------  Insert 						
							INSERT INTO  [dbo].[EmploymentSupervisorDetail]
								([EmploymentOATXNID]
								,[SupervisorName]
								,[SupervisorEmail]
								,[SupervisorWorkPhone]
								,[SupervisorFax]
								,[AddressID]
								,[CompanyID])
							VALUES
								(@EmploymentOATXNID 
								,RTRIM(LTRIM(@SupervisorName ))
								,RTRIM(LTRIM(@SupervisorEmail))
								,RTRIM(LTRIM(@SupervisorWorkPhone ))
								,RTRIM(LTRIM(@SupervisorFax ))
								,@ESD_AddressID
								,@CompanyID)					
						END
					ELSE	
						BEGIN  ---------   Update
							UPDATE  [dbo].[EmploymentSupervisorDetail]
								SET [SupervisorName] = RTRIM(LTRIM(@SupervisorName ))
								,[SupervisorEmail] = RTRIM(LTRIM(@SupervisorEmail ))
								,[SupervisorWorkPhone] = RTRIM(LTRIM(@SupervisorWorkPhone ))
								,[SupervisorFax] = RTRIM(LTRIM(@SupervisorFax ))
								,[AddressID] = @ESD_AddressID 
							WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
						END
				END
			ELSE
			    BEGIN
				    SELECT @ESD_AddressID = AddressID FROM dbo.EmploymentSupervisorDetail WITH (NOLOCK) WHERE   
						EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
				    DELETE FROM EmploymentSupervisorDetail WHERE EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
				    DELETE FROM AddressMaster WHERE AddressID = @ESD_AddressID AND CompanyID=@CompanyID
			    END	
			------ END EmploymentSupervisorDetail =====================================================
			----===================================================================================================


			----===================================================================================================
			--Vendor Pay 

			IF @VendorID<>0
				BEGIN
					IF(NOT EXISTS(SELECT 1 FROM dbo.EmploymentVendorPay  WITH(NOLOCK) 
							WHERE EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID)) 
						BEGIN
							INSERT INTO [dbo].[EmploymentVendorPay]
								([EmploymentOATXNID]
								,[VendorID]
								,[VendorPay]
								,[CompanyID])
							VALUES
								(@EmploymentOATXNID
								,@VendorID
								,@VendorPay
								,@CompanyID)			
						END
					ELSE
						BEGIN  -----------  Update
							UPDATE [dbo].[EmploymentVendorPay]
							SET [VendorID] = @VendorID
							,[VendorPay] = @VendorPay
							WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
						END
				END
			ELSE IF @VendorID = 0  ---------- Add Deleted Statement after ask to nehalbhai. for deleting a employement vendor record when vendorid passed as a zero value. It is added on 28/06/2016
				BEGIN
					DELETE FROM dbo.EmploymentVendorPay WHERE EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
				END 
			----===================================================================================================
			

			----===================================================================================================			
			/* ----- Insert into dbo.EmploymentWorkersCompORLiabilityIns Table    ---- */
			DECLARE @NewEmploymentWCorLInsID INT = 0
			SELECT  @NewEmploymentWCorLInsID = 	EmploymentWCorLInsID 
				FROM  [dbo].[EmploymentWorkersCompORLiabilityIns] WITH(NOLOCK)
				WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
			
			IF @NewEmploymentWCorLInsID IS NULL
				BEGIN
					SET @NewEmploymentWCorLInsID=0
				END 
			IF @IsWCorLIChecked=1
				BEGIN					
					IF(@NewEmploymentWCorLInsID=0) 
						BEGIN
							INSERT INTO [dbo].[EmploymentWorkersCompORLiabilityIns]
								([EmploymentOATXNID]
								,[IsWCorLIChecked]
								,[WorkersCompensationExpiry]
								,[LiabilityInsuranceExpiry]
								,[CompanyID])
							VALUES
								(@EmploymentOATXNID
								,@IsWCorLIChecked
								,@WorkersCompensationExpiry
								,@LiabilityInsuranceExpiry
								,@CompanyID)
	
							SET @NewEmploymentWCorLInsID = IDENT_CURRENT('EmploymentWorkersCompORLiabilityIns')
						END							
					ELSE
						BEGIN
							UPDATE [dbo].[EmploymentWorkersCompORLiabilityIns]
								SET [IsWCorLIChecked] = @IsWCorLIChecked
								,[WorkersCompensationExpiry] = @WorkersCompensationExpiry
								,[LiabilityInsuranceExpiry] = @LiabilityInsuranceExpiry
							WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
							
						END
				
					IF(@NewEmploymentWCorLInsID <> 0) 
						AND EXISTS(SELECT 1 FROM @DocumentATTACH HAVING COUNT(0)>0)
							BEGIN
								INSERT INTO [dbo].EmploymentWorkersCompORLiabilityInsDocument
									(EmploymentWCorLInsID
									,DocumentName
									,DocumentFile
									,DocumentExtension
									,DocumentType
									,CompanyID)  
								SELECT @NewEmploymentWCorLInsID
									   ,RTRIM(LTRIM(AttachmentName))
									   ,AttachedDocument
									   ,RTRIM(LTRIM(DocumentExtension))
									   ,RTRIM(LTRIM(DocumentType))
									   ,@CompanyID
								  FROM  @DocumentATTACH;
							END
				END
			ELSE
				BEGIN
					DELETE FROM EmploymentWorkersCompORLiabilityInsDocument WHERE EmploymentWCorLInsID=@NewEmploymentWCorLInsID AND CompanyID=@CompanyID
					DELETE FROM  EmploymentWorkersCompORLiabilityIns WHERE EmploymentOATXNID=@EmploymentOATXNID AND CompanyID=@CompanyID
				END
			
			
		  -- updte offer accepted pay rate detail for candidate
			IF(@OfferAcceptedID<>0 )
				BEGIN
					UPDATE [dbo].OfferAcceptedMaster
						SET	OfferAcceptedStartDate = @StartDate,
							OfferAcceptedEndDate = @EndDate,
							BillRateFromClient = @BillRate,
							PayRateToCandidate = @PayRate,
							PayRateTypeID = @PayRateTypeID,
							ModifiedBy = @UserID,
							ModifiedDate = GETDATE()
					WHERE OfferAcceptedID = @OfferAcceptedID AND CompanyID=@CompanyID
				
					IF(@PerDiemAmount <> 0 AND @PerDiemAmount IS NOT NULL)
						BEGIN
							IF(NOT EXISTS(SELECT 1 FROM OfferAcceptedPerDiem WHERE OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID ))
								BEGIN
									INSERT INTO OfferAcceptedPerDiem(OfferAcceptedID,PerDiemAmount,CompanyID)
									VALUES(@OfferAcceptedID,@PerDiemAmount,@CompanyID)
								END
							ELSE
								BEGIN
									UPDATE OfferAcceptedPerDiem SET PerDiemAmount=@PerDiemAmount 
									WHERE OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID
								END
						END 
				END
		END
	
	EXEC Beta_usp_IU_CandidateVisa @VisaID,@VisaExpiryDate,@VisaNote,@CandidateID,@CompanyID
	
	IF(EXISTS(SELECT 1 FROM CandidatePlanTxn  WITH(NOLOCK) WHERE CandidateID = @CandidateID  AND IsEnrollorDecline = 1 AND CompanyID=@CompanyID)) 
		BEGIN
			IF(@EmploymentProjectStatusMasterID = 8) -- When Consultant terminate start cobra process email send to Internal User
				BEGIN
					EXEC Beta_usp_AfterTerminateStartCobraProcess_Notification_ToUser @CandidateID,@CompanyID,@OfferAcceptedID
				END
		END
	
	SELECT @EmploymentOATXNID
	
	END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

