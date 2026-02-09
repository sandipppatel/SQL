CREATE PROCEDURE [Beta_Usp_IU_FieldGlassReq](

/*
--	Author		: Sweta Rana	
--	Updated On	: 14/2/2020
--	Description	: Insert FieldGlass Import requirement XML
--	Parameteres	: Exec [Beta_Usp_IU_FieldGlassReq]


Changed History
SrNo		Changed Date		Changed By				DESC
1			2024-Sep-25			Sandip Patel			Handle the XML Multiple main Node "StaffingOrder" ---> "StagingOrder[1]"

*/

@FieldglassData VARCHAR(MAX)-- = ''
)
AS
     BEGIN
         BEGIN TRY
             DECLARE @FieldGlassID INT= 0;
             DECLARE @FileContents VARCHAR(MAX);
             DECLARE @MyXML XML;
             DECLARE @NewXML XML;
             DECLARE @ReqID INT= 0;
             -- Requirement Insert Declaration

             DECLARE @RequirementID INT= 0, @RequirementCode VARCHAR(150)= NULL, @ClientJobCode VARCHAR(100)= NULL, @JobTitleID INT= 0, @JobTypeID INT= 0, @ClientID INT= 0, @CategoryID INT= 0, @PositionsOpened INT= 0, @Slots INT= 0, @RequirementOpenDate DATETIME= NULL, @RequirementCloseTentativeDate DATETIME= NULL, @RequirementDuration VARCHAR(120)= NULL, @RequirementJobDescription VARCHAR(MAX)= NULL, @ActualRequirement VARCHAR(MAX)= NULL, @IsClientUpdated BIT= NULL, @IsRequirementOpenDateASAP BIT= NULL, @DueDate DATETIME= NULL, @IsRemoteLocation BIT= 0, @Address1 VARCHAR(200)= NULL, @Address2 VARCHAR(200)= NULL, @ZIPCode VARCHAR(20)= NULL, @ZIPCodeID INT= 0, @AddressID INT= 0, @MandatorySkill1 VARCHAR(500)= NULL, @MandatorySkill2 VARCHAR(500)= NULL, @MandatorySkill3 VARCHAR(500)= NULL, @MandatorySkill4 VARCHAR(500)= NULL, @StatusID INT= 0, @VisaID INT= 0, @InterviewStartDate DATETIME= NULL, @InterviewEndDate DATETIME= NULL, @BillRateFromClient NUMERIC(9, 2)= 0, @PayRateToCandidate NUMERIC(9, 2)= 0, @PayRateTypeID INT= 0, @ClientContactTxnID INT= NULL, @RequirementManager INT= NULL, @ResourceCoordinator INT= NULL, @TeamLead INT= NULL, @AccountManager INT= NULL, @BDMUserID INT= 0, @SDMID INT= 0, @IsTLApproved BIT= 0, @ContractTypeIDs VARCHAR(MAX)= NULL, @HiringManagerID INT= NULL, @SubClientID INT= NULL, @SubjectLine VARCHAR(255)= NULL, @IsRAR BIT= 0, @IsVetsRequirement BIT= 0, @IsDeleted BIT= NULL, @CreatedOrModifiedBy INT= 0, @FLSAClassificationID INT= 0, @OverWriteKeywords VARCHAR(MAX)= NULL, @RequirementClientCategory VARCHAR(500)= NULL, @IsUnescortedNuclearAccess BIT= NULL, @IsExportControlRequirement BIT= NULL, @IsHeroBridgeRequirement BIT= NULL, @RequirementUpdateClientText VARCHAR(MAX)= NULL, @ClientJobTitle VARCHAR(250)= NULL, @IsJobPostInZipRecruiter BIT= NULL, @IsEmailToClientPartner BIT= NULL, @IsRequiredCFRCompliance BIT= NULL, @CompanyID TINYINT= NULL, @IsDOTPosition BIT= NULL, @ReasonForDeclinationID INT= NULL
			 ,@StatusComment  VARCHAR(500) = null
			,@DSDID INT=0
			,@IntakeCallOrSpotlightCallNotes VARCHAR(MAX)=NULL
			,@DepartmentID INT=NULL
	
             IF OBJECT_ID('tempdb..#FilterData') IS NOT NULL
                 DROP TABLE #FilterData;
             IF OBJECT_ID('tempdb..#FinalData') IS NOT NULL
                 DROP TABLE #FinalData;
             DECLARE @newXmlTable TABLE(xmlCol XML);
             --INSERT INTO FielGlass Master
             INSERT INTO FieldGlassMaster
             ([FieldglassData],
              [CreatedDate]
             )
             VALUES
             (@FieldglassData,
              GETDATE()
             );
             SET @FieldGlassID = IDENT_CURRENT('FieldGlassMaster');
             IF(@FieldGlassID IS NOT NULL
                AND @FieldGlassID > 0)
                 BEGIN
                     SET @FileContents =
                     (

				      SELECT TOP 1 REPLACE( CAST( FGM.FieldglassData AS NVARCHAR(MAX) ),'<?xml version="1.0" encoding="UTF-8"?>', '' ) 
				  FROM dbo.FieldGlassMaster  FGM WITH (NOLOCK) 
                         WHERE FGM.FieldglassID = @FieldGlassID
                         --SELECT TOP 1 FGM.FieldglassData
                         --FROM dbo.FieldGlassMaster  FGM WITH (NOLOCK) 
                         --WHERE FGM.FieldglassID = @FieldGlassID
                     );				 				
				 SET @MyXML= @FileContents
                         BEGIN
                             SET @NewXML = @MyXML;

                             --SET @NewXML.modify('delete (//Attachment)'); 
                             --Remove Attachment Tag if present in XML for Actual requirement
                             INSERT INTO @newXmlTable
                             VALUES(@NewXML);
                             WITH XMLNAMESPACES(DEFAULT 'jobPosting', 'http://www.w3.org/2001/XMLSchema-instance' AS xsi, 'jobPosting https://www.fieldglass.net/schema/InSiteJobPostingV2.xsd' AS schemaLocation)
                                  UPDATE @newXmlTable
                                    SET
                                        xmlCol.modify('delete StaffingOrder/Attachments');
                             SET @NewXML =
                             (
                                 SELECT xmlCol
                                 FROM @newXmlTable F
                             );
					    
                         END;
                     CREATE TABLE #FilterData
                     (InterviewStartDate            DATETIME,
                      PositionsOpened               INT,
                      Slots                         INT,
                      ClientJobCode                 VARCHAR(30),
                      RequirementCode               VARCHAR(50),
                      ClientID                      INT,
                      RequirementStartDate          DATETIME,
                      RequirementEndDate            DATETIME,
                      RequirementOpenDate           DATETIME,
                      RequirementCloseTentativeDate DATETIME,
                      Status                        VARCHAR(20),
                      VMSlegalPersonName            VARCHAR(100),
                      VMSFormatedPersonName         VARCHAR(100),
                      JobType                       VARCHAR(20),
                      JobTitle                      VARCHAR(100),
                      RequirementJobDescription     VARCHAR(MAX),
                      Address1                      VARCHAR(200),
                      Address2                      VARCHAR(200),
                      ZIPCode                       VARCHAR(8),
                      RateAmountType                VARCHAR(20),
                      BillRateFromClient            DECIMAL(8, 2),
                      PayRate                       DECIMAL(8, 2),
                      RequirementHoursPerWeek       DECIMAL(8, 2),
                     );
                     IF(@MyXML IS NOT NULL)
                         BEGIN
					
                             WITH XMLNAMESPACES(DEFAULT 'jobPosting', 'http://www.w3.org/2001/XMLSchema-instance' AS xsi, 'jobPosting https://www.fieldglass.net/schema/InSiteJobPostingV2.xsd' AS schemaLocation)
                                  INSERT INTO #FilterData
                                         SELECT FORMAT((fields.value('RequiredResponseDate[1]', 'DATETIME')), 'MM/dd/yyyy') AS InterviewStartDate,
                                                fields.value('PositionQuantity[1]', 'INT') AS PositionsOpened,
                                                fields.value('MaxSubmissionsAllowed[1]', 'INT') AS Slots,
                                                ISNULL(fields.value('(OrderId/IdValue)[1]', 'varchar(30)'), '') AS ClientJobCode,
                                                SUBSTRING(LTRIM(SUBSTRING((CAST((fields.value('(OrderId/IdValue)[1]', 'varchar(100)')) AS VARCHAR)), PATINDEX('%[0-9]%', (CAST((fields.value('(OrderId/IdValue)[1]', 'varchar(100)')) AS VARCHAR))), 1000)), 4, LEN((CAST((fields.value('(OrderId/IdValue)[1]', 'varchar(100)')) AS VARCHAR)))) AS RequirementCode,
                     --REPLACE(SUBSTRING((CAST((fields.value('(OrderId/IdValue)[1]', 'varchar(100)')) AS VARCHAR)), PATINDEX('%[0-9]%', (CAST((fields.value('(OrderId/IdValue)[1]', 'varchar(50)')) AS VARCHAR))), 1000), '0', '') AS RequirementCode,
                                                [dbo].GetClientIDFromCodeFromXML(fields.value('(ReferenceInformation/StaffingCustomerId/IdValue)[1]', 'varchar(10)')) AS ClientID,
                                                FORMAT((fields.value('(OrderId/@validFrom)[1]', 'DATETIME')), 'MM/dd/yyyy') AS RequirementStartDate,
                                                FORMAT((fields.value('(OrderId/@validTo)[1]', 'DATETIME')), 'MM/dd/yyyy') AS RequirementEndDate,
                                                FORMAT((fields.value('(StaffingPosition/PositionDateRange/StartDate)[1]', 'DATETIME')), 'MM/dd/yyyy') AS RequirementOpenDate,
                                                FORMAT((fields.value('(StaffingPosition/PositionDateRange/ExpectedEndDate)[1]', 'DATETIME')), 'MM/dd/yyyy') AS RequirementCloseTentativeDate,
                                                fields.value('(OrderId/Status)[1]', 'varchar(20)') AS Status,
                                                fields.value('(OrderContact/ContactInfo/PersonName/LegalName)[1]', 'varchar(50)') AS VMSlegalPersonName,
                                                fields.value('(OrderContact/ContactInfo/PersonName/FormattedName)[1]', 'varchar(50)') AS VMSFormatedPersonName,
                                                fields.value('(StaffingPosition/JobType)[1]', 'varchar(20)') AS JobType,
                                                fields.value('(StaffingPosition/PositionHeader/PositionTitle)[1]', 'varchar(100)') AS JobTitle,
                                                fields.value('(StaffingPosition/PositionHeader/FormattedPositionDescription)[1]', 'varchar(Max)') AS RequirementJobDescription,
                                                fields.value('(StaffingPosition/WorkSite/Address)[1]', 'varchar(200)') AS Address1,
                                                fields.value('(StaffingPosition/WorkSite/Address2)[1]', 'varchar(20)') AS Address2,
                                                fields.value('(StaffingPosition/WorkSite/PostalCode)[1]', 'varchar(8)') AS ZIPCode,
                                                fields.value('(StaffingPosition/Rates/BillAmount/@rateAmountPeriod)[1]', 'varchar(10)') AS RateAmountType,
                                                fields.value('(StaffingPosition/Rates/BillAmount)[1]', 'varchar(20)') AS BillRateFromClient,
                                                fields.value('(StaffingPosition/Rates/PayAmount)[1]', 'varchar(20)') AS PayRate,
                                                fields.value('(StaffingPosition/InvoiceInfo/HoursPerWeek)[1]', 'varchar(20)') AS RequirementHoursPerWeek
                                         FROM @NewXml.nodes('/*:StaffingOrder[1]') AS xml(fields);
                             DECLARE @Status VARCHAR(20)=
                             (
                                 SELECT Status
                                 FROM #FilterData
                             );

                             --Client Job Code already Exists in Requirement Master 

                             DECLARE @clientjc VARCHAR(100)= '';
                             DECLARE @clientJcCount INT= 0;
                             SET @clientjc =
                             (
                                 SELECT ClientJobCode
                                 FROM #FilterData
                             );
                             IF(@clientjc <> '')
                                 BEGIN
                                     PRINT(@clientjc);
                                     SET @clientJcCount =
                                     (
                                         SELECT COUNT(RequirementID)
                                         FROM RequirementMaster WITH (NOLOCK)
                                         WHERE CONTAINS(ClientJobCode, @clientjc)
                                     );
                                     PRINT(@clientJcCount);
                                     IF(@clientJcCount = 0)
                                         BEGIN
                                             SET @clientJcCount =
                                             (
                                                 SELECT COUNT(RequirementID)
                                                 FROM RequirementMaster WITH (NOLOCK)
                                                 WHERE CONTAINS(ActualRequirement, @clientjc)
                                             );
                                         END;
                                 END;
                             IF(@clientJcCount = 0)
                                 BEGIN
                                     IF(@Status = 'Submitted')
                                         BEGIN
                                             WITH CTE
                                                  AS(SELECT FORMAT(InterviewStartDate, 'MM/dd/yyyy') AS InterviewStartDate,
                                                            PositionsOpened,
                                                            Slots,
                                                            ClientJobCode,
                                                            CM.ClientID,
                                                            RequirmentCode = 'RCI-'+CM.ShortName+'-'+REPLACE(LTRIM(REPLACE(FD.RequirementCode, '0', ' ')), ' ', '0'),
                                                            FORMAT(ISNULL(RequirementOpenDate, RequirementStartDate), 'MM/dd/yyyy') AS RequirementOpenDate,
                                                            FORMAT(ISNULL(RequirementCloseTentativeDate, RequirementEndDate), 'MM/dd/yyyy') AS RequirementCloseTentativeDate,
                                                            StatusID =
                                                     (
                                                         SELECT 1 
                                                     --SELECT TOP 1 StatusID
                                                     --FROM StatusMaster SM WITH (NOLOCK)
                                                     --WHERE StatusName LIKE FD.Status
                                                     ),
                                                            AccountManager =
                                                     (
                                                         SELECT TOP 1 AccountManagerID
                                                         FROM ClientHolding CHT WITH (NOLOCK)
                                                         WHERE ClientID = FD.ClientID
                                                     ),
                                                            SDM =
                                                     (
                                                         SELECT TOP 1 SDMID
                                                         FROM ClientHolding CHT WITH (NOLOCK)
                                                         WHERE ClientID = FD.ClientID
                                                     ),
                                                            TeamLead =
                                                     (
                                                         SELECT TOP 1 TeamLeadID
                                                         FROM ClientHolding CHT WITH (NOLOCK)
                                                         WHERE ClientID = FD.ClientID
                                                     ),
                                                            BusinessDevelopmentManager =
                                                     (
                                                         SELECT TOP 1 BusinessDevelopmentManagerID
                                                         FROM ClientHolding CHT WITH (NOLOCK)
                                                         WHERE ClientID = FD.ClientID
                                                     ),
                                                            ResourceCoordinator =
                                                     (
                                                         SELECT TOP 1 ResourceCoordinatorID
                                                         FROM ClientHolding CHT WITH (NOLOCK)
                                                         WHERE ClientID = FD.ClientID
                                                     ),
                                                            VMSManagerID =
                                                     (
                                                         SELECT TOP 1 ClientContactTxnID
                                                         FROM ClientContactTxn CCT WITH (NOLOCK)
                                                         WHERE ClientID = FD.ClientID
                                                               AND ISActive = 1
                                                               AND Email LIKE '%'+FD.VMSlegalPersonName+'%'
                                                     --SELECT TOP 1 ClientContactTxnID
                                                     --FROM ClientContactTxn CCT WITH (NOLOCK)
                                                     --WHERE ClientID = FD.ClientID
                                                     --      AND ISActive = 1
                                                     --      AND Email LIKE '%'+FD.VMSFormatedPersonName+'%'
                                                     ),
                                                            VMSManagerID1 =
                                                     (
                                                         SELECT TOP 1 ClientContactTxnID
                                                         FROM ClientContactTxn CCT WITH (NOLOCK)
                                                         WHERE ClientID = FD.ClientID
                                                               AND ISActive = 1
                                                               AND Email LIKE '%'+FD.VMSFormatedPersonName+'%'
                                                     ),
                                                            JobTypeID =
                                                     (
                                                         SELECT TOP 1 JobTypeID
                                                         FROM JobTypeMaster JT WITH (NOLOCK)
                                                         WHERE JobTypeText LIKE '%'+FD.JobType+'%'
                                                     ),
                                                            JobTitle AS JobTitle,
                                                            JobTitleID =
                                                     (
                                                         SELECT TOP 1 JobTitleID
                                                         FROM JobTitleMaster JTM WITH (NOLOCK)
                                                         WHERE JTM.JobTitleText LIKE '%'+FD.JobTitle+'%'
                                                     ),
                                                            RequirementJobDescription AS RequirementJobDescription,
                                                            ISNULL(Address1, '') AS Address1,
                                                            ISNULL(Address2, '') AS Address2,
                                                            ISNULL(ZIPCode, '') AS ZIPCode,
                                                            ZIPCodeID =
                                                     (
                                                         SELECT TOP 1 ISNULL(ZIPCodeID, 0)
                                                         FROM ZIPCodeMaster
                                                         WHERE ZIPCode = FD.ZIPCode
                                                     ),
                                                            1 AS PayRateTypeID,
                                                            BillRateFromClient AS BillRateFromClient,
                                                            RequirementHoursPerWeek AS RequirementHoursPerWeek,
                                                            7 AS CategoryID,
                                                            subjectline = 'RCI-'+CM.ShortName+'-'+RequirementCode+' '+FD.JobTitle,
                                                            ActualRequirement = '<?xml version="1.0" encoding="UTF-8"?>'+CAST(@NewXML AS VARCHAR(MAX)),
                                                            0 AS IsRequirementOpenDateASAP
                                                     FROM #FilterData FD
                                                          JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = FD.ClientID)

                                                  -- SELECT ALL DATA AND ALSO Calculate Actual Billrate and Payrate to candidate
                                                  SELECT *,
                                                         ActualBillrate =
                                                  (
                                                      SELECT ActualBillRate
                                                      FROM [dbo].[MarkupRateForClient](CT.JobTitleID, CT.ClientID, CT.CategoryID, CT.BillRateFromClient, 1, NULL)
                                                  ),
                                                         PayRateToCandidate =
                                                  (
                                                      SELECT PayRate
                                                      FROM [dbo].[MarkupRateForClient](CT.JobTitleID, CT.ClientID, CT.CategoryID, CT.BillRateFromClient, 1, NULL)
                                                  ) INTO #FinalData
                                                  FROM CTE CT WITH (NOLOCK);
                                             DECLARE @JTID INT= 0;
                                             DECLARE @JTitle VARCHAR(200)= '';
                                             SET @JTID =
                                             (
                                                 SELECT JobTitleID
                                                 FROM #FinalData WITH (NOLOCK)
                                             );
                                             SET @JTitle =
                                             (
                                                 SELECT JobTitle
                                                 FROM #FinalData WITH (NOLOCK)
                                             );
                                             DECLARE @JobTitleIDTable TABLE(JobtitleID INT);
                                             IF(@JTID IS NULL)
                                                 BEGIN
                                                     INSERT INTO @JobTitleIDTable
                                                     EXEC [dbo].[Beta_usp_IU_JobTitleMaster]
                                                          0,
                                                          @JTitle,
                                                          1;
                                                     SET @JTID =
                                                     (
                                                         SELECT TOP 1 ISNULL(JobtitleID, 0)
                                                         FROM @JobTitleIDTable
                                                     );

                                                     --EXEC @JTID= Beta_usp_IU_JobTitleMaster 0,@JTitle,1
                                                 END;
                                             PRINT(@JTID);

                                             --SELECT * from #FinalData
                                             --SELECT DATA INTO Variables
                                             SELECT @RequirementID = NULL,
                                                    @RequirementCode = RequirmentCode,
                                                    @ClientJobCode = ClientJobCode,
                                                    @JobTitleID = @JTID,
                                                    @JobTypeID = JobTypeID,
                                                    @ClientID = ClientID,
                                                    @CategoryID = CategoryID,
                                                    @PositionsOpened = PositionsOpened,
                                                    @Slots = Slots,
                                                    @RequirementOpenDate = RequirementOpenDate,
                                                    @RequirementCloseTentativeDate = RequirementCloseTentativeDate,
                                                    @RequirementDuration = NULL,
                                                    @RequirementJobDescription = RequirementJobDescription,
                                                    @ActualRequirement = ActualRequirement,
                                                    @IsClientUpdated = 0,
                                                    @IsRequirementOpenDateASAP = IsRequirementOpenDateASAP,
                                                    @DueDate = NULL,
                                                    @IsRemoteLocation = 0,
                                                    @Address1 = Address1,
                                                    @Address2 = NULL,
                                                    @ZIPCode = ZIPCode,
                                                    @ZIPCodeID = ZIpCodeID,
                                                    @AddressID = NULL,
                                                    @MandatorySkill1 = NULL,
                                                    @MandatorySkill2 = NULL,
                                                    @MandatorySkill3 = NULL,
                                                    @MandatorySkill4 = NULL,
                                                    @StatusID = StatusID,
                                                    @VisaID = NULL,
                                                    @InterviewStartDate = InterviewStartDate,
                                                    @InterviewEndDate = NULL,
                                                    @BillRateFromClient = BillRateFromClient,
                                                    @PayRateToCandidate = PayRateToCandidate,
                                                    @PayRateTypeID = PayRateTypeID,
                                                    @ClientContactTxnID = ISNULL(VMSManagerID, VMSManagerID1),
                                                    @RequirementManager = NULL,
                                                    @ResourceCoordinator = ResourceCoordinator,
                                                    @TeamLead = TeamLead,
                                                    @AccountManager = AccountManager,
                                                    @BDMUserID = BusinessDevelopmentManager,
                                                    @SDMID = SDM,
                                                    @IsTLApproved = 0,
                                                    @ContractTypeIDs = NULL,
                                                    @HiringManagerID = NULL,
                                                    @SubClientID = NULL,
                                                    @SubjectLine = subjectline,
                                                    @IsRAR = 0,
                                                    @IsVetsRequirement = 0,
                                                    @IsDeleted = NULL,
                                                    @CreatedOrModifiedBy = 0,
                                                    @FLSAClassificationID = NULL,
                                                    @OverWriteKeywords = NULL,
                                                    @RequirementClientCategory = NULL,
                                                    @IsUnescortedNuclearAccess = NULL,
                                                    @IsExportControlRequirement = NULL,
                                                    @IsHeroBridgeRequirement = NULL,
                                                    @RequirementUpdateClientText = NULL,
                                                    @ClientJobTitle = NULL,
                                                    @IsJobPostInZipRecruiter = NULL,
                                                    @IsEmailToClientPartner = NULL,
                                                    @IsRequiredCFRCompliance = NULL,
                                                    @CompanyID = 1,
                                                    @IsDOTPosition = NULL,
                                                    @ReasonForDeclinationID = NULL
                                             FROM #FinalData;
                                             IF NOT EXISTS
                                             (
                                                 SELECT ISNULL(RequirementID, 0)
                                                 FROM RequirementMaster
                                                 WHERE RequirementCode = @RequirementCode
                                             )
                                                 BEGIN
                                                     DECLARE @RequirementIDTable TABLE(RequirementID INT NULL);
                                                     PRINT('IN');
                                                     INSERT INTO @RequirementIDTable
                                                     EXEC [dbo].[Beta_usp_IU_RequirementDetail]
                                                          @RequirementID,
                                                          @RequirementCode,
                                                          @ClientJobCode,
                                                          @JobTitleID,
                                                          @JobTypeID,
                                                          @ClientID,
                                                          @CategoryID,
                                                          @PositionsOpened,
                                                          @Slots,
                                                          @RequirementOpenDate,
                                                          @RequirementCloseTentativeDate,
                                                          @RequirementDuration,
                                                          @RequirementJobDescription,
                                                          @ActualRequirement,
                                                          @IsClientUpdated,
                                                          @IsRequirementOpenDateASAP,
                                                          @DueDate,
                                                          @IsRemoteLocation,
                                                          @Address1,
                                                          @Address2,
                                                          @ZIPCode,
                                                          @ZIPCodeID,
                                                          @AddressID,
                                                          @MandatorySkill1,
                                                          @MandatorySkill2,
                                                          @MandatorySkill3,
                                                          @MandatorySkill4,
                                                          @StatusID,
                                                          @VisaID,
                                                          @InterviewStartDate,
                                                          @InterviewEndDate,
                                                          @BillRateFromClient,
                                                          @PayRateToCandidate,
                                                          @PayRateTypeID,
                                                          @ClientContactTxnID,
                                                          @RequirementManager,
                                                          @ResourceCoordinator,
                                                          @TeamLead,
                                                          @AccountManager,
                                                          @BDMUserID,
                                                          @SDMID,
                                                          @IsTLApproved,
                                                          @ContractTypeIDs,
                                                          @HiringManagerID,
                                                          @SubClientID,
                                                          @SubjectLine,
                                                          @IsRAR,
                                                          @IsVetsRequirement,
														  NULL,  --@SkillIDStr
                                                          @IsDeleted,
                                                          @CreatedOrModifiedBy,
                                                          @FLSAClassificationID,
                                                          @OverWriteKeywords,
                                                          @RequirementClientCategory,
                                                          @IsUnescortedNuclearAccess,
                                                          @IsExportControlRequirement,
                                                          @IsHeroBridgeRequirement,
                                                          @RequirementUpdateClientText,
                                                          @ClientJobTitle,
                                                          @IsJobPostInZipRecruiter,
                                                          @IsEmailToClientPartner,
                                                          @IsRequiredCFRCompliance,
                                                          @CompanyID,
                                                          @IsDOTPosition,
                                                          DEFAULT,
                                                          DEFAULT,
                                                          @ReasonForDeclinationID
														  ,@StatusComment
														  ,@DSDID
														  ,@IntakeCallOrSpotlightCallNotes
														  ,@DepartmentID
                                                     PRINT(@ReqID);
                                                     SET @ReqID =
                                                     (
                                                         SELECT ISNULL(RequirementID, 0)
                                                         FROM @RequirementIDTable
                                                     );
                                                     IF(@ReqID > 0)
                                                         BEGIN
                                                             PRINT(@ReqID);
                                                             DECLARE @Rcode VARCHAR(150), @CID INT= 0, @RID INT= 0, @CJobcode VARCHAR(100);
                                                             SELECT @Rcode = RequirementCode,
                                                                    @RID = RequirementID,
                                                                    @CID = ClientID,
                                                                    @CJobcode = ClientJobCode
                                                             FROM RequirementMaster WITH (NOLOCK)
                                                             WHERE RequirementID = @ReqID;
                                                             UPDATE FieldGlassMaster
                                                               SET
                                                                   RequirementCode = @Rcode,
                                                                   RequirementID = @RID,
                                                                   ClientID = @CID,
                                                                   RequirementClientCode = @CJobcode,
													  FGStatus=@Status
                                                             WHERE FieldglassID = @FieldGlassID;
                                                             SELECT @ReqID;
                                                         END;
                                                 END;
                                             ELSE
                                                 BEGIN
									    UPDATE FieldGlassMaster SET FGStatus=@Status,RequirementClientCode=@clientjc WHERE FieldglassID = @FieldGlassID;
                                                     SELECT @ReqID;
										   
                                                 END;
                                         END;
                                     ELSE
                                         BEGIN
								 UPDATE FieldGlassMaster SET FGStatus=@Status,RequirementClientCode=@clientjc WHERE FieldglassID = @FieldGlassID;
                                             SELECT @ReqID;
                                         END;
                                 END;
                             ELSE
                                 BEGIN
						   UPDATE FieldGlassMaster SET FGStatus=@Status,RequirementClientCode=@clientjc WHERE FieldglassID = @FieldGlassID;
                                     SELECT @ReqID;
                                 END;
                         END;
                 END;
			  
             --SELECT FieldglassID,FieldglassData FROM FieldGlassMaster WITH(NOLOCK)WHERE FieldglassID = @@IDENTITY  
		   
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

