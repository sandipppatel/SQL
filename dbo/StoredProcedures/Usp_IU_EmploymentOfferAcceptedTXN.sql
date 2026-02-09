
CREATE PROCEDURE [dbo].[Usp_IU_EmploymentOfferAcceptedTXN]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 08-01-2016
-- Description	: Insert/update EmploymentOfferAcceptedTXN
-- Parameters	: Exec [usp_IU_EmploymentOfferAcceptedTXN] 
-- Select * from EmploymentOfferAcceptedTXN 
-- =============================================
 
@AccountManagerID INT =0
,@RequirementID INT =0
,@EmploymentOATXNID	int =0


,@EmploymentStartDate datetime = null
,@IsEligibleForOT bit =0
,@IsBenefitsOffered bit =0
,@GenderID int = 0
,@HumanRaceID int = 0
,@PayRate numeric(18,2) = 0
,@BillRate numeric(18,2) = 0
,@CtoCPayRate numeric(18,2) = 0
,@PayRateTypeID int = 0

-- Parameters for EmploymentDetail Table
,@WorkEmail varchar(255) = NULL
,@WorkPhone varchar(20)= NULL
,@WorkFax  varchar(20)= NULL
,@ED_Address1 varchar(200)= NULL
,@ED_Address2 varchar(200)= NULL
,@ED_ZipCode nvarchar(15)= NULL
,@ED_ZipCodeID INT = 0
--,@AddressID int = 0

-- Parameters for EmploymentEnd Table
,@EmploymentExpectedEndDate datetime = NULL
,@UserID int =0 


-- Commented by NEHAL 0 03/31/2017---Parameters for EmploymentMedicalHlthIns Table
--,@MonthlyWorkingHrs numeric(5,2) = 0
--,@IsHlthInsAccepted bit =0 

--,@EMHI_IsMedicalHlthIns bit =0 
--,@EMHI_HlthInsCoverage int =0
--,@EMHI_EmployeeContribution numeric(18,2) = 0
--,@EMHI_EmployerContribution numeric(18,2) = 0

--,@EDVH_IsDentalAndVisionHlthIns bit =0 
--,@EDVH_HlthInsCoverage int =0 
--,@EDVH_EmployeeContribution numeric(18,2) = 0
--,@EDVH_EmployerContribution numeric(18,2) = 0
---------------------------------------------------------------------------------------

-- Parameters for EmploymentProjectStatusDetail Table
,@EmploymentProjectStatusMasterID int =NULL
,@ProjectStatusComment varchar(1000) = NULL
,@ProjectStatusDate datetime = NULL

-- Parameters for dbo.EmploymentSupervisorDetail Table
,@SupervisorName varchar(100) = NULL
,@SupervisorEmail varchar(255)= NULL
,@SupervisorWorkPhone varchar(20)=NULL
,@SupervisorFax varchar(20)= NULL

,@ESD_Address1 varchar(200)= NULL
,@ESD_Address2 varchar(200)= NULL
,@ESD_ZipCode nvarchar(15)= NULL
,@ESD_ZipCodeID INT = 0
-- Parameters for dbo.EmploymentVendorPay Table
,@VendorID int =0 
,@VendorPay numeric(18,2)= null
,@PerDiemAmount numeric(18,2)= null
-- Parameters for dbo.EmploymentWorkersCompORLiabilityIns Table
,@IsWCorLIChecked bit = 0
,@WorkersCompensationExpiry datetime =NULL
,@LiabilityInsuranceExpiry datetime = null


,@CandidateID			int =0 
,@VisaID				int =0 
,@VisaExpiryDate	varchar(20)= NULL
,@VisaNote			varchar(500)= NULL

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
	IF @WorkPhone IS NOT  NULL
		BEGIN
			SET @WorkPhone=REPLACE(@WorkPhone,'-','')
		END
	IF @WorkFax IS NOT  NULL
		BEGIN
			SET @WorkFax=REPLACE(@WorkFax,'-','')
		END
	
	
	 IF (@RequirementID<>0)
		BEGIN
			UPDATE RequirementUserTxn SET AccountManager=@AccountManagerID WHERE RequirementID=@RequirementID
		END	 
	 IF (@EmploymentOATXNID<>0)
		BEGIN
			/* ----- Insert into dbo.EmploymentEnd Table    ---- */
				DECLARE @EndDate as datetime=null
				SELECT TOP 1 @EndDate=ED.EmploymentExpectedEndDate FROM EmploymentEnd ED WITH(NOLOCK) WHERE ED.EmploymentOATXNID=@EmploymentOATXNID
							ORDER BY ED.ModifiedDate DESC

					IF (DATEDIFF(day, @EndDate, @EmploymentExpectedEndDate)<>0  or DATEDIFF(day, @EndDate, @EmploymentExpectedEndDate) is null )
						BEGIN
							INSERT INTO [dbo].[EmploymentEnd]([EmploymentOATXNID],[EmploymentExpectedEndDate],[ModifiedDate],[UserID])
							VALUES(@EmploymentOATXNID,@EmploymentExpectedEndDate ,GETDATE() ,@UserID )
						END

			
			/* ----- Insert into Employment Table    ---- */
			IF(NOT EXISTS (SELECT 1 FROM dbo.[Employment] WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID)) 
				Begin   ------------  Insert 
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
							   ,ModifiedDate)
						 VALUES
							   (@EmploymentOATXNID, 
							   @EmploymentStartDate,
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
							   ,GETDATE())
				END
			ELSE
				BEGIN
						UPDATE [dbo].[Employment]
						   SET 
								[EmploymentStartDate] = @EmploymentStartDate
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
						 WHERE EmploymentOATXNID = @EmploymentOATXNID
				END
			
			
			-------------------------  All Values are needed. ---------------  				
			/* ----- Insert into EmploymentDetail Table    ---- */


			DECLARE @AID int = NULL, @AddressID int =Null

			if ((@ED_Address1 is not null AND @ED_Address1 <> '')
					 OR (@ED_Address2 is not null and @ED_Address2  <> '')
					 OR (@ED_ZIPCode is not null and @ED_ZIPCode  <> ''))
			BEGIN
				---------- Add IF Condition Statement after ask to nehalbhai while reviewing. It is added on 28/06/2016, becuase of If no data available in Table then return  nothing value, sothat add if conditional statement, 
					--Select @AddressID = isnull(AddressID,0)  from dbo.[EmploymentDetail] WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID
					IF exists (Select  1  from dbo.[EmploymentDetail] WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID)
						BEGIN
							Select @AddressID = AddressID  from dbo.[EmploymentDetail] WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID
						END
					Else 
						BEGIN
							SET @AddressID = null 
						END
					 --add/update addressmaster
					 Exec dbo.usp_IU_AddressMaster 
												 @ED_Address1
												,@ED_Address2
												,@ED_ZIPCode
												,@ED_ZipCodeID
												,@AddressID
												,@AID output

				IF (@AddressID IS NULL)
					BEGIN
						Set @AddressID = @AID
					END
			END

			IF ((@WorkEmail is not null AND @WorkEmail <> '')
					 OR (@WorkPhone is not null and @WorkPhone  <> '')
					 OR (@WorkFax is not null and @WorkFax  <> '') 
					 OR(@AddressID <> 0))
					 --AND (@AddressID is not null and @AddressID  <> 0 AND RTRIM(LTRIM(@AddressID)) <> '')
				BEGIN
			   	
					IF(NOT EXISTS(Select 1 From dbo.[EmploymentDetail] WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID)) 
						Begin   ------------  Insert 
								INSERT INTO [dbo].[EmploymentDetail]
										   ([EmploymentOATXNID]
										   ,[WorkEmail]
										   ,[WorkPhone]
										   ,[WorkFax]
										   ,[AddressID])
									 VALUES
										   (@EmploymentOATXNID
										   ,RTRIM(LTRIM(@WorkEmail))
										   ,RTRIM(LTRIM(@WorkPhone))
										   ,RTRIM(LTRIM(@WorkFax))
										   ,@AddressID)
					END
					ELSE
						BEGIN    ------------  Update 
								UPDATE [dbo].[EmploymentDetail]
								   SET [WorkEmail] = RTRIM(LTRIM(@WorkEmail))
									  ,[WorkPhone] = RTRIM(LTRIM(@WorkPhone))
									  ,[WorkFax] = RTRIM(LTRIM(@WorkFax))
									  ,[AddressID] = @AddressID
								 WHERE [EmploymentOATXNID] = @EmploymentOATXNID
						END						
				END
			ELSE
				BEGIN
					UPDATE [dbo].[EmploymentDetail]
								   SET [WorkEmail] = RTRIM(LTRIM(@WorkEmail))
									  ,[WorkPhone] = RTRIM(LTRIM(@WorkPhone))
									  ,[WorkFax] = RTRIM(LTRIM(@WorkFax))
									  ,[AddressID] = NULL
								 WHERE [EmploymentOATXNID] = @EmploymentOATXNID
				END
			
			---=====================================


			/* ----- Insert into EmploymentProjectStatusDetail Table    ---- */

			IF (@EmploymentProjectStatusMasterID<>1)
				BEGIN
					UPDATE [dbo].EmploymentOfferAcceptedTXN 
						SET IsEmployee = 0
					WHERE EmploymentOATXNID = @EmploymentOATXNID
				END			
			--Commented By NEHAL T - 03/31/2013-------------------------------------------------------------------------
			--IF @IsHlthInsAccepted=1 
			--	BEGIN
			--		IF  @EDVH_IsDentalAndVisionHlthIns=1 
			--			BEGIN
			--				/* ----- Insert into EmploymentDentalAndVisionHlthIns Table    ---- */
			--				if(NOT EXISTS (Select 1 From dbo.EmploymentDentalAndVisionHlthIns  WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID)) 
			--					Begin   ------------  Insert 
			--							INSERT INTO [dbo].[EmploymentDentalAndVisionHlthIns]
			--								   ([EmploymentOATXNID]
			--								   ,[IsHlthInsAccepted]
			--								   ,[IsDentalAndVisionHlthIns]
			--								   ,[HlthInsCoverage]
			--								   ,[MonthlyWorkingHrs]
			--								   ,[EmployeeContribution]
			--								   ,[EmployerContribution])
			--							 VALUES
			--								   (@EmploymentOATXNID
			--								   ,@IsHlthInsAccepted
			--								   ,@EDVH_IsDentalAndVisionHlthIns
			--								   ,@EDVH_HlthInsCoverage
			--								   ,@MonthlyWorkingHrs
			--								   ,@EDVH_EmployeeContribution
			--								   ,@EDVH_EmployerContribution)	
			--					END
			--				ELSE
			--					BEGIN    ------------  Update
			--							UPDATE [dbo].[EmploymentDentalAndVisionHlthIns]
			--								   SET [IsHlthInsAccepted] = @IsHlthInsAccepted
			--									  ,[IsDentalAndVisionHlthIns] = @EDVH_IsDentalAndVisionHlthIns
			--									  ,[HlthInsCoverage] = @EDVH_HlthInsCoverage
			--									  ,[MonthlyWorkingHrs] = @MonthlyWorkingHrs
			--									  ,[EmployeeContribution] = @EDVH_EmployeeContribution
			--									  ,[EmployerContribution] = @EDVH_EmployerContribution
			--								 WHERE [EmploymentOATXNID] = @EmploymentOATXNID
			--					END	
			--			END
			--		ELSE
			--			BEGIN
			--				DELETE FROM EmploymentDentalAndVisionHlthIns WHERE EmploymentOATXNID=@EmploymentOATXNID
			--			END

			--		IF @EMHI_IsMedicalHlthIns=1
			--			BEGIN
			--				IF(NOT EXISTS(SELECT 1 FROM dbo.EmploymentMedicalHlthIns WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID)) 
			--					BEGIN   ------------  Insert 
			--							INSERT INTO [dbo].[EmploymentMedicalHlthIns]
			--								   ([EmploymentOATXNID]
			--								   ,[IsHlthInsAccepted]
			--								   ,[IsMedicalHlthIns]
			--								   ,[HlthInsCoverage]
			--								   ,[MonthlyWorkingHrs]
			--								   ,[EmployeeContribution]
			--								   ,[EmployerContribution])
			--							 VALUES
			--								   (@EmploymentOATXNID
			--								   ,@IsHlthInsAccepted
			--								   ,@EMHI_IsMedicalHlthIns
			--								   ,@EMHI_HlthInsCoverage
			--								   ,@MonthlyWorkingHrs
			--								   ,@EMHI_EmployeeContribution
			--								   ,@EMHI_EmployerContribution)


			--					END
			--				ELSE
			--					BEGIN --------  Update
			--								UPDATE [dbo].[EmploymentMedicalHlthIns]
			--									   SET [IsHlthInsAccepted] = @IsHlthInsAccepted
			--										  ,[IsMedicalHlthIns] = @EMHI_IsMedicalHlthIns
			--										  ,[HlthInsCoverage] = @EMHI_HlthInsCoverage
			--										  ,[MonthlyWorkingHrs] = @MonthlyWorkingHrs
			--										  ,[EmployeeContribution] = @EMHI_EmployeeContribution
			--										  ,[EmployerContribution] = @EMHI_EmployerContribution
			--									 WHERE [EmploymentOATXNID] = @EmploymentOATXNID
			--					END
			--			END
			--		ELSE
			--			BEGIN
			--				DELETE FROM EmploymentMedicalHlthIns WHERE EmploymentOATXNID=@EmploymentOATXNID
			--			END
			--	END
			--ELSE
			--	BEGIN
			--		DELETE FROM EmploymentDentalAndVisionHlthIns WHERE EmploymentOATXNID=@EmploymentOATXNID
			--		DELETE FROM EmploymentMedicalHlthIns WHERE EmploymentOATXNID=@EmploymentOATXNID
			--	END
			-----------------------------------------------------------------------------------------------
			/* ----- Insert into dbo.[EmploymentProjectStatusDetail]  Table    ---- */

			IF(@EmploymentProjectStatusMasterID IS NOT NULL AND @EmploymentProjectStatusMasterID<>0)
				BEGIN
					IF(NOT EXISTS(Select 1 From dbo.[EmploymentProjectStatusDetail] WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID)) 
				Begin   ------------  Insert 
						INSERT INTO [dbo].[EmploymentProjectStatusDetail]
							([EmploymentProjectStatusMasterID]
							,[EmploymentOATXNID]
							,[ProjectStatusComment]
							,[ProjectStatusDate])
						VALUES
							(@EmploymentProjectStatusMasterID
							,@EmploymentOATXNID
							,RTRIM(LTRIM(@ProjectStatusComment))
							,@ProjectStatusDate)
				END
			ELSE
				BEGIN
						UPDATE dbo.EmploymentProjectStatusDetail
							SET EmploymentProjectStatusMasterID = @EmploymentProjectStatusMasterID
								,[ProjectStatusComment] = RTRIM(LTRIM(@ProjectStatusComment))
								,[ProjectStatusDate] = @ProjectStatusDate
							WHERE [EmploymentOATXNID] = @EmploymentOATXNID

				END	
				END



	 			
 			/* ----- Insert into dbo.EmploymentSupervisorDetail  Table    ---- */
			SET @AID = NULL
			DECLARE @ESD_AddressID  int =null

			IF ((@ESD_Address1 is not null AND @ESD_Address1 <> '')
					 OR (@ESD_Address2 is not null and @ESD_Address2  <> '')
					 OR (@ESD_ZipCode is not null and @ESD_ZipCode  <> ''))
			BEGIN
				---------- Add IF Condition Statement after ask to nehalbhai while reviewing. It is added on 28/06/2016, becuase of If no data available in Table then return  nothing value, sothat add if conditional statement, 
				--SELECT @ESD_AddressID   = ISNULL(AddressID,0)  FROM dbo.EmploymentSupervisorDetail WITH(NOLOCK)WHERE EmploymentOATXNID = @EmploymentOATXNID
				IF EXISTS (SELECT  1  FROM dbo.EmploymentSupervisorDetail WITH(NOLOCK)WHERE EmploymentOATXNID = @EmploymentOATXNID)
					BEGIN
						Select @ESD_AddressID = AddressID   FROM dbo.EmploymentSupervisorDetail WITH(NOLOCK)WHERE EmploymentOATXNID = @EmploymentOATXNID
					END
				
					
					 --add/update addressmaster
					 IF ((@ESD_Address1 is null OR @ESD_Address1 = '')
						AND (@ESD_ZipCode is not null and @ESD_ZipCode = ''))					 
						BEGIN
							Select @ESD_AddressID = AddressID From dbo.EmploymentSupervisorDetail WITH (NOLOCK) WHERE   EmploymentOATXNID = @EmploymentOATXNID				    
							DELETE FROM AddressMaster WHERE AddressID = @ESD_AddressID
							SET @ESD_AddressID = NULL
						END
					ELSE
						BEGIN
							 EXEC dbo.usp_IU_AddressMaster 
									@ESD_Address1
									,@ESD_Address2
									,@ESD_ZipCode
									,@ESD_ZipCodeID
									,@ESD_AddressID
									,@AID output


								IF (@ESD_AddressID IS NULL)
									BEGIN
										Set @ESD_AddressID = @AID
									END
						END
			END			
		 		
			IF ((@SupervisorName is not null AND @SupervisorName <> '')
					 OR (@SupervisorEmail is not null and @SupervisorEmail  <> '')
					 OR (@SupervisorWorkPhone is not null and @SupervisorWorkPhone  <> '') 
					 OR (@SupervisorFax is not null and @SupervisorFax  <> '')
				OR  (@ESD_AddressID <> 0))
			BEGIN
			
					IF(NOT EXISTS(Select 1 From dbo.EmploymentSupervisorDetail WITH (NOLOCK) WHERE   EmploymentOATXNID = @EmploymentOATXNID)) 
						Begin   ------------  Insert 						
								INSERT INTO  [dbo].[EmploymentSupervisorDetail]
									   ([EmploymentOATXNID]
									   ,[SupervisorName]
									   ,[SupervisorEmail]
									   ,[SupervisorWorkPhone]
									   ,[SupervisorFax]
									   ,[AddressID])
								 VALUES
									   (@EmploymentOATXNID 
									   ,RTRIM(LTRIM(@SupervisorName ))
									   ,RTRIM(LTRIM(@SupervisorEmail))
									   ,RTRIM(LTRIM(@SupervisorWorkPhone ))
									   ,RTRIM(LTRIM(@SupervisorFax ))
									   ,@ESD_AddressID)					
						END
					ELSE	
						BEGIN  ---------   Update
				
							
									UPDATE  [dbo].[EmploymentSupervisorDetail]
									   SET [SupervisorName] = RTRIM(LTRIM(@SupervisorName ))
										  ,[SupervisorEmail] = RTRIM(LTRIM(@SupervisorEmail ))
										  ,[SupervisorWorkPhone] = RTRIM(LTRIM(@SupervisorWorkPhone ))
										  ,[SupervisorFax] = RTRIM(LTRIM(@SupervisorFax ))
										  ,[AddressID] = @ESD_AddressID 
									 WHERE [EmploymentOATXNID] = @EmploymentOATXNID 
						END
			END
			ELSE
			    BEGIN
				    Select @ESD_AddressID = AddressID From dbo.EmploymentSupervisorDetail WITH (NOLOCK) WHERE   EmploymentOATXNID = @EmploymentOATXNID
				    DELETE FROM EmploymentSupervisorDetail WHERE EmploymentOATXNID = @EmploymentOATXNID
				    DELETE FROM AddressMaster WHERE AddressID = @ESD_AddressID
			    END	
			------ END =====================================================

			IF @VendorID<>0
				BEGIN
					IF(NOT EXISTS(SELECT 1 FROM dbo.EmploymentVendorPay  WITH(NOLOCK) WHERE EmploymentOATXNID = @EmploymentOATXNID)) 
						BEGIN
								INSERT INTO [dbo].[EmploymentVendorPay]
									   ([EmploymentOATXNID]
									   ,[VendorID]
									   ,[VendorPay])
								 VALUES
									   (@EmploymentOATXNID
									   ,@VendorID
									   ,@VendorPay)			
						END
					ELSE
						BEGIN  -----------  Update
									UPDATE [dbo].[EmploymentVendorPay]
									   SET [VendorID] = @VendorID
										  ,[VendorPay] = @VendorPay
									 WHERE [EmploymentOATXNID] = @EmploymentOATXNID
						END
				END
			ELSE IF @VendorID = 0  ---------- Add Deleted Statement after ask to nehalbhai. for deleting a employement vendor record when vendorid passed as a zero value. It is added on 28/06/2016
				BEGIN
					DELETE FROM dbo.EmploymentVendorPay WHERE EmploymentOATXNID = @EmploymentOATXNID
				END 
			/* ----- Insert into dbo.EmploymentWorkersCompORLiabilityIns Table    ---- */
			Declare @NewEmploymentWCorLInsID int = 0
			IF @IsWCorLIChecked=1
				BEGIN
					
					IF(NOT EXISTS(SELECT 1 FROM dbo.EmploymentWorkersCompORLiabilityIns WITH (NOLOCK) Where  EmploymentOATXNID = @EmploymentOATXNID)) 
						Begin   ------------  Insert 	
									INSERT INTO [dbo].[EmploymentWorkersCompORLiabilityIns]
										   ([EmploymentOATXNID]
										   ,[IsWCorLIChecked]
										   ,[WorkersCompensationExpiry]
										   ,[LiabilityInsuranceExpiry])
									 VALUES
										   (@EmploymentOATXNID
										   ,@IsWCorLIChecked
										   ,@WorkersCompensationExpiry
										   ,@LiabilityInsuranceExpiry)
	
									Set @NewEmploymentWCorLInsID = IDENT_CURRENT('EmploymentWorkersCompORLiabilityIns')
						END							
					ELSE
						BEGIN   -----------  Update
									UPDATE [dbo].[EmploymentWorkersCompORLiabilityIns]
										   SET [IsWCorLIChecked] = @IsWCorLIChecked
											  ,[WorkersCompensationExpiry] = @WorkersCompensationExpiry
											  ,[LiabilityInsuranceExpiry] = @LiabilityInsuranceExpiry
										 WHERE [EmploymentOATXNID] = @EmploymentOATXNID
								 
									Select  @NewEmploymentWCorLInsID = 	EmploymentWCorLInsID from  [dbo].[EmploymentWorkersCompORLiabilityIns]
										WHERE [EmploymentOATXNID] = @EmploymentOATXNID
						END
				
					if(@NewEmploymentWCorLInsID <> 0 AND @NewEmploymentWCorLInsID IS NOT NULL) 
						and exists(Select 1 from @DocumentATTACH having COUNT(0)>0)
						BEGIN				
						 /* ----- Insert into dbo.EmploymentWorkersCompORLiabilityInsDocument Table    ---- */
							 INSERT INTO [dbo].EmploymentWorkersCompORLiabilityInsDocument
								(
									 EmploymentWCorLInsID
									,DocumentName
									,DocumentFile
									,DocumentExtension
									,DocumentType
								)  
								SELECT @NewEmploymentWCorLInsID
									   ,RTRIM(LTRIM(AttachmentName))
									   ,AttachedDocument
									   ,RTRIM(LTRIM(DocumentExtension))
									   ,RTRIM(LTRIM(DocumentType))
								  FROM  @DocumentATTACH;
						END
			END
			ELSE
				BEGIN
					SELECT @NewEmploymentWCorLInsID=EmploymentWCorLInsID FROM  EmploymentWorkersCompORLiabilityIns WITH(NOLOCK) WHERE EmploymentOATXNID=@EmploymentOATXNID
					DELETE FROM EmploymentWorkersCompORLiabilityInsDocument WHERE EmploymentWCorLInsID=@NewEmploymentWCorLInsID
					DELETE FROM  EmploymentWorkersCompORLiabilityIns WHERE EmploymentOATXNID=@EmploymentOATXNID
				END
			
			--PERDIAM AMOUNT
			DECLARE @OfferAcceptedID INT=0
			SELECT  @OfferAcceptedID=oaTxn.OfferAcceptedID from OfferAcceptedTXN oaTxn WITH(NOLOCK)
				INNER JOIN EmploymentOfferAcceptedTXN eTxn WITH(NOLOCK)
					ON eTxn.OfferAcceptedTXNID=oaTxn.OfferAcceptedTXNID
				WHERE eTxn.EmploymentOATXNID=@EmploymentOATXNID

		  -- updte offer accepted pay rate detail for candidate
		  IF(@OfferAcceptedID<>0 )
			 BEGIN
				UPDATE [dbo].OfferAcceptedMaster
							SET	
								OfferAcceptedStartDate = @EmploymentStartDate,
								OfferAcceptedEndDate = @EmploymentExpectedEndDate,
								BillRateFromClient = @BillRate,
								PayRateToCandidate = @PayRate,
								PayRateTypeID = @PayRateTypeID,
								ModifiedBy = @UserID,
								ModifiedDate = GETDATE()
							WHERE OfferAcceptedID = @OfferAcceptedID						
				END

			IF(@OfferAcceptedID<>0 and (@PerDiemAmount <> 0 and @PerDiemAmount is not null))
				BEGIN
					IF(NOT EXISTS(SELECT 1 FROM OfferAcceptedPerDiem WHERE OfferAcceptedID=@OfferAcceptedID))
						BEGIN
							INSERT INTO OfferAcceptedPerDiem(OfferAcceptedID,PerDiemAmount)
								VALUES(@OfferAcceptedID,@PerDiemAmount)
						END
					ELSE
						BEGIN
							UPDATE OfferAcceptedPerDiem SET PerDiemAmount=@PerDiemAmount WHERE OfferAcceptedID=@OfferAcceptedID
						END
				END
			--END 

		END


	IF(@CandidateID!=0)
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM [CandidateVisa] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				BEGIN
					IF(@VisaID!=0)				
						BEGIN
							INSERT INTO [dbo].[CandidateVisa]
									( 
										 VisaID
										,VisaExpiryDate
										,CandidateID
										,VisaNote
									)  
								VALUES 
									(            
									     @VisaID
										,@VisaExpiryDate
										,@CandidateID
										,@VisaNote
									) 
						END
				END	
			ELSE
				BEGIN
					IF(@VisaID!=0)	
						BEGIN
							UPDATE  [dbo].[CandidateVisa] 
							SET 
								VisaID=@VisaID
								,VisaExpiryDate=@VisaExpiryDate
								,VisaNote = @VisaNote
							WHERE CandidateID=@CandidateID
						END						
				END	
		END
		 
     SELECT @EmploymentOATXNID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

