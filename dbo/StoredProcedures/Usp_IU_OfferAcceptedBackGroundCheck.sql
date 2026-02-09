
CREATE PROCEDURE [Usp_IU_OfferAcceptedBackGroundCheck]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 04-12-2015
-- Description	: Insert/update Usp_IU_BackGroundCheck
-- Parameters	: Exec [Usp_IU_OfferAcceptedBackGroundCheck]  '2015-11-01', NULL, 28316
-- =============================================
	@BackgroundAndDrugCheckID INT=0	
	,@OfferAcceptedID INT =0	
	,@ApplicableSSN	VARCHAR(250)=null
	,@HiringBackgroundAndDrugCheckStatus VARCHAR(250)=null
	,@DrugSpecimenNumber  VARCHAR(250)=null
	,@LaboratoryName  VARCHAR(500)=null
	,@DrugTestComment  VARCHAR(MAX)=null

	,@AlternateName	VARCHAR(100)=null
	,@AlternateContact	VARCHAR(20)=null
	,@AlternateEmail	VARCHAR(255)=null
	,@RelationshipOfContact	VARCHAR(50)=null
	,@IsRegisteredNurse	BIT=0
	,@LicenseNumber	VARCHAR(200)=NULL
	,@LicenseExpirationDate	DATETIME=NULL
	,@IsAdmittedToCrime BIT=0
	,@CRAddress VARCHAR(200)=NULL
	,@CRZIPCode VARCHAR(15)=NULL
	,@CRZIPCodeID INT = 0
	
	,@IsEquipmentNeeded BIT = 0
	,@EquipmentDetail VARCHAR(MAX) = NULL

	,@CandidateCompanyName VARCHAR(100)=NULL
	,@CompanyContactNumber VARCHAR(20)=NULL
	,@CompanyEIN VARCHAR(50)=NULL
	,@CCAddress VARCHAR(200)=NULL
	,@CCZIPCode VARCHAR(15)=NULL
	,@CCZIPCodeID INT = 0
	,@CContactName VARCHAR(100)=NULL
	,@CCDesignation VARCHAR(50)=NULL
	,@CCContactNumber VARCHAR(20)=NULL	     	     	
	,@CompanyContactEmail	VARCHAR(255)=NULL
	,@PassthroughDetails VARCHAR(1000)=NULL
	,@ActualWorkOrderText VARCHAR(MAX)=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		DECLARE @BGDCID INT=0
		IF (@ApplicableSSN='')
			BEGIN
				SET @ApplicableSSN=NULL
			END
		IF (@HiringBackgroundAndDrugCheckStatus='')
			BEGIN
				SET @HiringBackgroundAndDrugCheckStatus=NULL
			END

		IF (@AlternateName is null)
			BEGIN
				SET @AlternateName = ''
			END

		IF (@ApplicableSSN IS NULL AND @HiringBackgroundAndDrugCheckStatus IS NULL)
			BEGIN
				SET @OfferAcceptedID=0
			END
		IF(@OfferAcceptedID<>0)
			BEGIN
				IF(NOT EXISTS(SELECT 1 FROM HiringBackgroundAndDrugCheck WITH(NOLOCK) WHERE OfferAcceptedID=@OfferAcceptedID))
					BEGIN
						INSERT INTO HiringBackgroundAndDrugCheck(
								OfferAcceptedID,ApplicableSSN,HiringBackgroundAndDrugCheckStatus)
							VALUES (@OfferAcceptedID,@ApplicableSSN,@HiringBackgroundAndDrugCheckStatus)
						SET @BGDCID = IDENT_CURRENT('HiringBackgroundAndDrugCheck')
					END
				ELSE
					BEGIN
						SELECT @BackgroundAndDrugCheckID=BackgroundAndDrugCheckID FROM HiringBackgroundAndDrugCheck WITH(NOLOCK) WHERE OfferAcceptedID=@OfferAcceptedID

						UPDATE HiringBackgroundAndDrugCheck SET OfferAcceptedID=@OfferAcceptedID
							,ApplicableSSN=@ApplicableSSN
							,HiringBackgroundAndDrugCheckStatus=@HiringBackgroundAndDrugCheckStatus
						WHERE BackgroundAndDrugCheckID=@BackgroundAndDrugCheckID 
				
						SET @BGDCID = @BackgroundAndDrugCheckID
					END					
			END		

	IF @BGDCID<>0
		BEGIN
			--DRUGTEST
			IF NOT EXISTS(SELECT  1 FROM DrugTest WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID)
				BEGIN
					INSERT INTO DrugTest(BackgroundAndDrugCheckID,DrugSpecimenNumber,LaboratoryName,DrugTestComment)
						VALUES(@BGDCID,@DrugSpecimenNumber,@LaboratoryName,@DrugTestComment)
				END
			ELSE
				BEGIN
					UPDATE  DrugTest SET DrugSpecimenNumber=@DrugSpecimenNumber
					,LaboratoryName=@LaboratoryName
					,DrugTestComment=@DrugTestComment
						WHERE BackgroundAndDrugCheckID= @BGDCID
				END
			--END DRUGTEST
			
			--AlternatePointOfContact
			IF NOT EXISTS(SELECT  1 FROM AlternatePointOfContact WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID)
				BEGIN
					INSERT INTO AlternatePointOfContact(ContactName,ContactNumber,Email,RelationshipOfContact,BackgroundAndDrugCheckID)
						VALUES(@AlternateName,@AlternateContact,@AlternateEmail,@RelationshipOfContact,@BGDCID)
				END
			ELSE
				BEGIN
					UPDATE  AlternatePointOfContact SET ContactName=@AlternateName	
					,ContactNumber=@AlternateContact
					,Email=@AlternateEmail
					,RelationshipOfContact=@RelationshipOfContact
						WHERE BackgroundAndDrugCheckID= @BGDCID
				END
			--END AlternatePointOfContact

			--NursingInformation
			IF(@IsRegisteredNurse=1)
				BEGIN
					IF NOT EXISTS(SELECT  1 FROM NursingInformation WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID)
						BEGIN
							INSERT INTO NursingInformation(IsRegisteredNurse,LicenseNumber,LicenseExpirationDate,BackgroundAndDrugCheckID)
								VALUES(@IsRegisteredNurse,@LicenseNumber,@LicenseExpirationDate,@BGDCID)
						END
					ELSE
						BEGIN
							UPDATE  NursingInformation SET IsRegisteredNurse=@IsRegisteredNurse
							,LicenseNumber=@LicenseNumber
							,LicenseExpirationDate=@LicenseExpirationDate
								WHERE BackgroundAndDrugCheckID= @BGDCID
						END
				END
			ELSE
				BEGIN
					DELETE FROM NursingInformation WHERE BackgroundAndDrugCheckID=@BGDCID
				END
			--END NursingInformation
			
			--AdmittedToCrime
			--DECLARE @CRZIPCodeID int=NULL
			IF(@CRZIPCodeID = 0)
				BEGIN
					SELECT @CRZIPCodeID=ZIPCodeID FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@CRZIPCode
				END
			IF(@CRZIPCodeID = 0)
				BEGIN
					SET @CRZIPCodeID =NULL
				END
			DECLARE @AdmittedToCrimeID int=0
			IF NOT EXISTS(SELECT  1 FROM AdmittedToCrime WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID)
				BEGIN
					INSERT INTO AdmittedToCrime(IsAdmittedToCrime,BackgroundAndDrugCheckID,Address1,ZIPCodeID)
						VALUES(@IsAdmittedToCrime,@BGDCID,@CRAddress,@CRZIPCodeID)
					SET @AdmittedToCrimeID= IDENT_CURRENT('AdmittedToCrime')					
				END
			ELSE
				BEGIN					
					UPDATE  AdmittedToCrime SET IsAdmittedToCrime=@IsAdmittedToCrime
						,Address1=@CRAddress
						,ZIPCodeID=@CRZIPCodeID
						WHERE BackgroundAndDrugCheckID= @BGDCID
				END
			--END AdmittedToCrime	

			--Equipment Tracking Information			
			DECLARE @EquipmentTrackingInformationID int=0
			IF NOT EXISTS(SELECT  1 FROM EquipmentTrackingInformation WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID)
				BEGIN
					INSERT INTO EquipmentTrackingInformation(IsEquipmentNeeded,EquipmentDetail, BackgroundAndDrugCheckID)
						VALUES(@IsEquipmentNeeded,@EquipmentDetail,@BGDCID)
					SET @EquipmentTrackingInformationID= IDENT_CURRENT('EquipmentTrackingInformation')					
				END
			ELSE
				BEGIN					
					UPDATE  EquipmentTrackingInformation 
						SET IsEquipmentNeeded=@IsEquipmentNeeded
							,EquipmentDetail=@EquipmentDetail						
						WHERE BackgroundAndDrugCheckID= @BGDCID
				END
			--END Equipment Tracking Information


			--CandidateCompany
			--DECLARE @CCZIPCodeID INT=NULL
			IF(@CCZIPCodeID = 0)
				BEGIN
					SELECT @CCZIPCodeID=ZIPCodeID FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@CCZIPCode
				END
			IF(@CCZIPCodeID = 0)
				BEGIN
					SET @CCZIPCodeID =NULL
				END


			DECLARE @CandidateCompanyID INT=0
			IF NOT EXISTS(SELECT  1 FROM CandidateCompany WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID)
				BEGIN
					INSERT INTO CandidateCompany(CandidateCompanyName,CompanyContactNumber,CompanyEIN,Address1,ZIPCodeID,BackgroundAndDrugCheckID)
							VALUES(@CandidateCompanyName,@CompanyContactNumber,@CompanyEIN,@CCAddress,@CCZIPCodeID,@BGDCID)
							SET @CandidateCompanyID= IDENT_CURRENT('CandidateCompany')
					IF @CandidateCompanyID<>0
						BEGIN
							INSERT INTO CandidateCompanyContact(ContactEmail,ContactName,ContactNumber,Designation,CandidateCompanyID)
								VALUES(@CompanyContactEmail,@CContactName,@CCContactNumber,@CCDesignation,@CandidateCompanyID)
						END
				END
			ELSE
				BEGIN
					UPDATE CandidateCompany SET CandidateCompanyName=@CandidateCompanyName
							,CompanyContactNumber=@CompanyContactNumber
							,CompanyEIN=@CompanyEIN
							,Address1=@CCAddress
							,ZIPCodeID=@CCZIPCodeID
							WHERE BackgroundAndDrugCheckID=@BGDCID
						
						SELECT @CandidateCompanyID=CandidateCompanyID FROM  CandidateCompany WITH(NOLOCK)
									WHERE BackgroundAndDrugCheckID=@BGDCID
						IF @CandidateCompanyID<>0
							BEGIN
								UPDATE  CandidateCompanyContact SET ContactEmail=@CompanyContactEmail
									,ContactName=@CContactName
									,ContactNumber=@CCContactNumber
									,Designation=@CCDesignation 
									WHERE CandidateCompanyID=@CandidateCompanyID
							END
					
				END
			--END CandidateCompany
			
			--PassthroughDetail
			IF NOT EXISTS(SELECT  1 FROM PassthroughDetail WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID)
				BEGIN
					INSERT INTO PassthroughDetail(PassthroughDetails,BackgroundAndDrugCheckID)
					VALUES(@PassthroughDetails,@BGDCID)
				END
			ELSE
				BEGIN
					UPDATE  PassthroughDetail SET PassthroughDetails=@PassthroughDetails
						WHERE BackgroundAndDrugCheckID= @BGDCID
				END
			--END PassthroughDetail	

			--ActualWorkOrder
			IF NOT EXISTS(SELECT  1 FROM ActualWorkOrder WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID)
				BEGIN
					INSERT INTO ActualWorkOrder(ActualWorkOrderText,BackgroundAndDrugCheckID)
					VALUES(@ActualWorkOrderText,@BGDCID)
				END
			ELSE
				BEGIN
					UPDATE  ActualWorkOrder SET ActualWorkOrderText=@ActualWorkOrderText
						WHERE BackgroundAndDrugCheckID= @BGDCID
				END
			--END ActualWorkOrder	

		END
		select @BGDCID as BGDCID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

