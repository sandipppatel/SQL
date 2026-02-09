
CREATE PROCEDURE [dbo].[Beta_usp_Insert_OfferAccepetd_Notification_ToUser] 
/*              
Author  : HARESH KYADA              
Created On : 01/02/2019              
Description : Selection for offer accpeted  Notification Details...............              
Parameters : EXEC  [dbo].[Beta_usp_Insert_OfferAccepetd_Notification_ToUser] 11440585,2623,2,1                 
              
--Update History :-              
------------------------------------------------------------------------------------------------------              
--SrNo.     UpdatedDate          UpdatedBy               Description              
--1         16-July-2024       Shailesh Desai			 CAB ID 10530              
--2         08-10-2024         Srishti Gaur				 CABID:10893         
--3			04 March 2025      Srishti Gaur				 making currency symbol dynamic
--4			22 Apr 2025		   Vaibhavi Raval			 Replace SP-ATS URL -> TA-ATS URL
*/              
              
@SelectionID         INT     = 0,              
@UserID              INT     = 0,              
@MailType            INT     = 0,              
@ClientAccountTypeID INT     = 0,              
@CompanyID           TINYINT = 0              
AS              
     BEGIN              
         BEGIN TRY              
             SET NOCOUNT ON;              
              
			 DECLARE @currency Nvarchar(20) = '';
			 DECLARE @EmailBody NVARCHAR(MAX)= NULL;              
             DECLARE @FromEmailID INT= 0;              
             DECLARE @Ext VARCHAR(5)= NULL;              
             DECLARE @CurrentUserEmail VARCHAR(255)= NULL;              
             DECLARE @CurrentUserName VARCHAR(50)= '';              
             DECLARE @LoginUserEmail VARCHAR(50)= '';              
             SELECT @Ext = ISNULL(Extension, ''),              
                    @FromEmailID = FM.FromEmailID,              
                    @CurrentUserEmail = UM.UserEmail,              
                    @CurrentUserName = UM.DisplayUserName,              
                    @LoginUserEmail = um.UserEmail              
             FROM UserMaster UM WITH (NOLOCK)              
                  INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = um.UserID              
                  INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON uct.FromEmailID = FM.FromEmailID              
                                                                 AND FM.IsActive = 1              
             WHERE UM.UserID = @UserID              
                   AND uct.ClientAccountTypeID = @ClientAccountTypeID              
                   AND UCT.CompanyID = @CompanyID;          
				   
             DECLARE @CandidateName VARCHAR(150)= NULL;              
             DECLARE @CandidateEmail VARCHAR(255)= NULL;              
             DECLARE @HomePhone VARCHAR(20)= NULL;              
             DECLARE @WorkPhone VARCHAR(20)= NULL;              
             DECLARE @MobilePhone VARCHAR(20)= NULL;              
             DECLARE @ClientName VARCHAR(200)= NULL;              
             DECLARE @AMName VARCHAR(50)= NULL;              
             DECLARE @RequirementCode VARCHAR(50)= NULL;              
             DECLARE @RequirementJobTitle VARCHAR(150)= NULL;              
             DECLARE @RequirementAddress VARCHAR(150)= NULL;              
             DECLARE @RequirementDuration VARCHAR(150)= NULL;              
             DECLARE @Skills VARCHAR(1000)= NULL;              
             DECLARE @JobDesc VARCHAR(MAX)= NULL;              
             DECLARE @HireType VARCHAR(50)= NULL;              
             DECLARE @BillRate NVARCHAR(10)= NULL;              
             DECLARE @PayRate NVARCHAR(20)= NULL;              
             DECLARE @OverTimeRate NVARCHAR(20)= NULL;              
             DECLARE @PerDiemRate NVARCHAR(20)= NULL;              
             DECLARE @PayRateType NVARCHAR(50)= NULL;              
             DECLARE @ExemptStatus VARCHAR(50)= NULL;              
             DECLARE @ActualBillRate NVARCHAR(20)= NULL;              
             DECLARE @VMSName VARCHAR(100)= '';              
             DECLARE @RequirementID INT= 0;             
             DECLARE @CandidateID INT= 0;              
             DECLARE @url VARCHAR(1000)= NULL;              
             DECLARE @Subject VARCHAR(200)= NULL;              
			 DECLARE @ClientHiringManagerName VARCHAR(100)= NULL;              
			 DECLARE @ProjectStartDate VARCHAR(20)=NULL;              
             DECLARE @ClientID INT= 0;              
              
			 --Added By Sweta Bhavin's Request to send email to AM,SDM,TL              
			 DECLARE @AMEMail VARCHAR(MAX)= NULL;              
			 DECLARE @SDMEMail VARCHAR(MAX)= NULL;              
			 DECLARE @TLEMail VARCHAR(MAX)= NULL;              
			 DECLARE @TREmail VARCHAR(MAX)= NULL;              
			 DECLARE @DSDEmail Varchar(255)=NULL              
			 DECLARE @DFEmail Varchar(255)=NULL
			 DECLARE @SourceProsUrl VARCHAR(500)=NULL
              
             IF @MailType = 1 -- FIRST TIME MOVE IN OFFER ACCPETED EMAI TO USER              
                 BEGIN              
                     SELECT @EmailBody = ViewContent              
                     FROM ViewMaster WITH (NOLOCK)              
                     WHERE ViewPath = '/Views/MailTemplate/InternalOfferAccpetedNotification.cshtml'              
                           AND CompanyID = @CompanyID;              
                     --SELECT @url = KeyValue              
                     --FROM AppConfig WITH (NOLOCK)              
                     --WHERE KeyText = 'SiteURL'              
                     --      AND CompanyID = @CompanyID;
					 SELECT @SourceProsUrl = KeyValue    
						FROM AppConfig    
						WHERE CompanyID = @CompanyID AND KeyText = 'TalentArbor.SiteURL';
                     SELECT @CandidateID = s.CandidateID,              
                            @CandidateName = ISNULL(NULLIF(CONCAT(CC.FirstName, ' ', NULLIF(CONCAT(CC.LastName, ' '), ' ')), ''), CC.Email),              
                            @HireType = ISNULL(HSM.HiringStatusText, ''),              
                            @ClientName = ISNULL(CM.ClientName, ''),              
                            @RequirementCode = ISNULL(RM.RequirementCode, ''),              
                            @RequirementJobTitle = ISNULL(JTM.JobTitleText, ''),              
                            @JobDesc = ISNULL(RM.RequirementJobDescription, ''),              
                            @RequirementID = RM.RequirementID,              
                            @RequirementAddress = CASE              
                                                      WHEN RM.IsRemoteLocation = 1              
                                                      THEN 'Remote'              
                                                      ELSE AD.CityName+','+Ad.StateName              
                                                  END,              
                            @AMName = ISNULL(ACname.DisplayUserName, ''),       
							@currency = ISNULL(cms.CurrencySymbol,'$'),      
                            @ActualBillRate = @currency+LTRIM(RTRIM(CONVERT( VARCHAR(20), (ISNULL(OAM.ActualBillRate, 0))))),              
                            @BillRate = @currency+LTRIM(RTRIM(CONVERT(       VARCHAR(20), (ISNULL(OAM.BillRateFromClient, 0))))),              
                            @PayRate = @currency+LTRIM(RTRIM(CONVERT(        VARCHAR(20), (ISNULL(OAM.PayRateToCandidate, 0))))),              
                            @OverTimeRate = @currency+LTRIM(RTRIM(CONVERT(   VARCHAR(20), (ISNULL(              
                                                                                           (              
                                                                                               SELECT TOP 1 ExemptOverTimeRate              
                                                                                               FROM EmploymentRate ER WITH (NOLOCK)              
                                                                                               WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID              
                                                                                           ), 0))))),              
                            @PerDiemRate = @currency+LTRIM(RTRIM(CONVERT(    VARCHAR(20), (ISNULL(OAPD.PerDiemAmount, 0))))),              
                            @PayRateType = ISNULL(PTM.PayRateTypeText, ''),              
                            @ExemptStatus = CASE              
							WHEN RM.FLSAClassificationID = 1              
                                                THEN 'Exempt'              
                                                ELSE 'Non-Exempt'              
                                            END,              
                            @ClientID = CM.ClientID,              
							@SDMEMail =ISNULL(SDM.UserEmail,''),              
							@TLEMail= ISNULL(TeamLead.UserEmail,''),              
							@AMEMail=ISNULL(AcName.UserEmail,''),              
							@DSDEmail=DSD.UserEmail,              
							@DFEmail=DF.UserEmail      
                     FROM Selection s WITH (NOLOCK)              
                          INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID              
                          INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = s.SelectionID              
                          INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID              
                          INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAm.OfferAcceptedID = OAT.OfferAcceptedID              
                          INNER JOIN PayRateTypeMaster PTM WITH (NOLOCK) ON PTM.PayRateTypeID = OAM.PayRateTypeID              
                          LEFT OUTER JOIN OfferAcceptedPerDiem OAPD WITH (NOLOCK) ON OAPD.OfferAcceptedID = OAM.OfferAcceptedID              
                          INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID              
                          INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID              
                          INNER JOIN CandidateMaster CC WITH (NOLOCK) ON CC.CandidateID = S.CandidateID              
                          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID              
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID              
                          INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID              
                          INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID              
                          LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager              
                          LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID              
                          LEFT JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID              
						  LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON RUT.TeamLead=TeamLead.UserID              
						  LEFT JOIN UserMaster SDM WITH(NOLOCK) ON RUT.SDMID=SDM.UserID              
						  LEFT JOIN UserMaster DSD WITH(NOLOCK) ON RUT.DSDID=DSD.UserID              
						  LEFT JOIN UserMaster DF WITH(NOLOCK) ON RUT.DirectorFulfillmentID=DF.UserID        
						  LEFT JOIN CurrencyMaster cms WITH(NOLOCK) ON cms.CountryID = rm.CountryID      
                     WHERE s.SelectionID = @SelectionID              
                           AND MS.ActionTaken = 7              
                           AND SS.ActionID = 7              
                           AND ss.CompanyID = @CompanyID;              
              
      ----Added By Sweta Bhavin's Request to send email to Recruiter Who submitted the candidate              
              
         SET @TREmail =STUFF(              
                      (              
                                              SELECT+';'+UM.UserEmail              
                                              FROM Selection S WITH(NOLOCK)               
            INNER JOIN CandidateMaster CM WITH(NOLOCK)              
             ON CM.CandidateID=S.CandidateID                        INNER JOIN MultipleSelection MS WITH(NOLOCK)              
             ON MS.SelectionID=S.SelectionID and ms.ActionTaken=3              
             INNER JOIN UserMaster UM WITH (NOLOCK) ON MS.UserID=UM.UserID              
			--INNER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON UCT.UserID = UM.UserID               
                                                   --INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON fem.FromEmailID = Uct.FromEmailID              
               --AND FEM.ClientAccountTypeID = 1              
                                              WHERE um.IsActive = 1              
                                                     AND S.SelectionID=@SelectionID              
                                                   -- AND um.RoleID IN(8,35,36)              
                                              FOR XML PATH('')              
          ), 1, 1, '')              
              
                     IF(@EmailBody IS NOT NULL)              
                         BEGIN              
                             DECLARE @reqCode VARCHAR(50);              
                             DECLARE @EmailText NVARCHAR(MAX);              
         DECLARE @CCTo VARCHAR(MAX);              
                             SET @EmailText = @EmailBody;              
                             DECLARE @FinaleURL VARCHAR(500);              
                             --http://localhost:52728/en-us/Front/Stages/ViewSubmissionDetails?selid=10949189              
        --Added By Sweta Bhavin's request              
              
        IF (@SDMEmail IS NOT NULL AND @SDMEmail<>'')              
        BEGIN               
         SET @CCTo=ISNULL(@SDMEmail,'')              
        END              
       IF ((@TLEMail IS NOT NULL AND @TLEMail<>'') AND (@SDMEmail IS NOT NULL AND @SDMEmail<>'') )              
        BEGIN              
         SET @CCTo+=';'+ISNULL(@TLEMail,'')               
        END              
       ELSE IF (@TLEMail IS NOT NULL AND @TLEMail<>'')              
        BEGIN               
         SET @CCTo=ISNULL(@TLEMail,'')               
        END              
              
       IF((@AMEmail IS NOT NULL AND @AMEmail<>'') AND ( (@SDMEmail IS NOT NULL AND @SDMEmail<>'')  OR (@TLEMail IS NOT NULL AND @TLEMail<>'') ))              
        BEGIN              
         SET @CCTo+=';'+ISNULL(@AMEmail,'')               
        END              
       ELSE IF (@AMEmail IS NOT NULL AND @AMEmail<>'')              
        BEGIN              
         SET @CCTo=ISNULL(@TREmail,'')              
        END              
                 
       IF((@TREmail IS NOT NULL AND @TREmail<>'') AND ( (@SDMEmail IS NOT NULL AND @SDMEmail<>'')  OR (@TLEMail IS NOT NULL AND @TLEMail<>'') ) OR (@AMEmail IS NOT NULL OR @AMEmail<>''))              
        BEGIN              
         SET @CCTo+=';'+ISNULL(@TREmail,'')               
        END              
       ELSE IF (@TREmail IS NOT NULL AND @TREmail<>'')              
        BEGIN              
         SET @CCTo=ISNULL(@TREmail,'')              
        END              
              
       IF((@DSDEmail IS NOT NULL and @DSDEmail<>'') AND (@TREmail IS NOT NULL and @TREmail<>'') OR ( (@SDMEmail IS NOT NULL AND  @SDMEmail<>'')  OR @TLEMail IS NOT NULL AND @TLEMail <> '') OR (@AMEmail IS NOT NULL OR @AMEmail<>'') )              
        BEGIN              
         SET @CCTo+=';'+ISNULL(@DSDEmail,'')               
        END              
       ELSE IF (@DSDEmail IS NOT NULL AND @DSDEmail<>'')              
        BEGIN              
         SET @CCTo=ISNULL(@DSDEmail,'')              
        END              
              
		IF((@DFEmail IS NOT NULL and @DFEmail<>'') AND (@DSDEmail IS NOT NULL and @DSDEmail<>'') OR (@TREmail IS NOT NULL and @TREmail<>'') OR ( (@SDMEmail IS NOT NULL AND  @SDMEmail<>'')  OR @TLEMail IS NOT NULL AND @TLEMail <> '')   
		    OR (@AMEmail IS NOT NULL OR @AMEmail<>'') )              
		        BEGIN              
		         SET @CCTo+=';'+ISNULL(@DFEmail,'')               
		        END              
		       ELSE IF (@DFEmail IS NOT NULL AND @DFEmail<>'')              
		 BEGIN              
				SET @CCTo=ISNULL(@DFEmail,'')              
         END              
              
                             SET @EmailText = REPLACE(@EmailText, '#CandidateName#', @CandidateName);              
                             SET @EmailText = REPLACE(@EmailText, '#RequirementID#', STR(@RequirementID));              
                             SET @EmailText = REPLACE(@EmailText, '#JobTitle#', @RequirementJobTitle);              
                             SET @EmailText = REPLACE(@EmailText, '#RequirementID#', LTRIM(RTRIM(STR(@RequirementID))));              
                             SET @EmailText = REPLACE(@EmailText, '#Worklocation#', @RequirementAddress);              
                             SET @EmailText = REPLACE(@EmailText, '#JobDescription#', @JobDesc);              
                             SET @EmailText = REPLACE(@EmailText, '#ClientName#', @ClientName);              
                             SET @EmailText = REPLACE(@EmailText, '#AMName#', @AMName);              
                             SET @EmailText = REPLACE(@EmailText, '#Hiretype#', @HireType);              
                             SET @EmailText = REPLACE(@EmailText, '#Billrate#', @BillRate);              
                             SET @EmailText = REPLACE(@EmailText, '#Payrate#', @PayRate);              
                             SET @EmailText = REPLACE(@EmailText, '#OTrate#', @OverTimeRate);              
                             SET @EmailText = REPLACE(@EmailText, '#Perdiemrate#', @PerDiemRate);              
                             SET @EmailText = REPLACE(@EmailText, '#ExemptStatus#', @ExemptStatus);              
                             SET @EmailText = REPLACE(@EmailText, '#PayRateType#', @PayRateType);              
                             SET @EmailText = REPLACE(@EmailText, '#ActualBillRate#', ISNULL(@ActualBillRate, ''));               
                             --user sign replace               
                             SET @EmailText = REPLACE(@EmailText, '#ExtNo#', 'Ext:'+@Ext);              
                             SET @EmailText = REPLACE(@EmailText, '#UserEmail#', @CurrentUserEmail);              
                             SET @EmailText = REPLACE(@EmailText, '#UserName#', @CurrentUserName);              
                  
                             ----==============set subject based on resume status======================-              
                             ----========set email to and cc based on resume status==================---              
                             DECLARE @EmailTo VARCHAR(500)= NULL;              
                             SELECT @EmailTo = keyValue              
                             FROM AppConfig(NOLOCK)              
                             WHERE KeyText = 'Notification.Hired.MoveInProgress.EmailTo'              
                                   AND CompanyID = @CompanyID;              
                             IF(@ClientID = 110)              
                                 BEGIN              
                                    -- SET @EmailTo = 'hr@rangam.com;ar@rangam.com';              
           SELECT @EmailTo = keyValue              
          FROM AppConfig(NOLOCK)              
          WHERE KeyText = 'Notification.Inhouse.EmailTo'              
          AND CompanyID = @CompanyID;              
              
          SET @CCTo=NULL -- Added By Sweta Bhavin's Request              
                                 END;              
                     DECLARE @ID INT= 0;              
                             SET @FromEmailID = ISNULL(@FromEmailID, 1);              
                             EXEC Beta_usp_IU_EmailNotificationToUser              
                                  @EmailTo,              
                                  '',              
                                  @CCTo,              
                                  'New offer moved to on-boarding level',              
                                  @EmailText,              
                                  @FromEmailID,              
                                  @UserID,              
                                  @CompanyID,              
                                  @ID OUTPUT;              
                         END;              
                 END;              
             IF @MailType = 2 --REFERRAL EMAIL TO USER               
                 BEGIN              
                     SELECT @EmailBody = ViewContent              
                     FROM ViewMaster WITH (NOLOCK)              
                     WHERE ViewPath = '/Views/MailTemplate/InternalCandidateReferralNotification.cshtml'              
                           AND CompanyID = @CompanyID;              
                     DECLARE @RCandidateName VARCHAR(150)= NULL;              
                     DECLARE @ReferredName VARCHAR(200)= NULL;              
                     DECLARE @ReferredEmail VARCHAR(50)= NULL;              
                     DECLARE @ReferredPhone VARCHAR(50)= NULL;              
                     DECLARE @ReferredRelationship VARCHAR(150)= NULL;              
                     DECLARE @ReferredClient VARCHAR(150)= NULL;              
                     DECLARE @IsRCIEmployee VARCHAR(150)= NULL;              
                     DECLARE @RRequirementCode VARCHAR(50)= NULL;              
                     DECLARE @RClientName VARCHAR(150)= NULL;              
                     SELECT @RCandidateName = REPLACE(ISNULL(CM.FirstName, ''), ' ', '')+' '+RTRIM(ISNULL(cm.LastName, '')),              
                            @ReferredName = ISNULL(ReferredName, ''),              
                            @ReferredEmail = ISNULL(ReferredEmail, ''),                                  
							@ReferredPhone = ISNULL(STUFF(STUFF(ReferredPhone, 4, 0, '-'), 8, 0, '-'), ''),              
                            @ReferredRelationship = ISNULL(ReferredRelationship, ''),              
                            @RClientName = ISNULL(CMTR.ClientName, ''),              
                            @IsRCIEmployee = IIF(IsRCIEmployee = 1, 'Yes', 'No'),              
                            @RRequirementCode = ISNULL(RM.RequirementCode, '')              
                     FROM CandidateReferral CR WITH (NOLOCK)              
                          LEFT JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CR.CandidateID              
                          LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID              
                          LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = CR.CandidateID              
                          LEFT JOIN ClientMaster CMTR WITH (NOLOCK) ON CMTR.ClientID = CR.ClientID              
                     WHERE S.SelectionID = @SelectionID              
                           AND (CR.ReferredName IS NOT NULL              
                                OR CR.ReferredPhone IS NOT NULL              
                                OR CR.ReferredEmail IS NOT NULL)              
                     OPTION(RECOMPILE);              
                     IF(@EmailBody IS NOT NULL              
                        AND @ReferredName IS NOT NULL              
                        AND @ReferredEmail IS NOT NULL              
                        AND @ReferredPhone IS NOT NULL)              
                         BEGIN              
                             DECLARE @EmailTemplate VARCHAR(MAX);              
                             SET @EmailTemplate = @EmailBody;              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#CandidateName#', ISNULL(@RCandidateName, ''));              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#ReferredName#', ISNULL(@ReferredName, ''));              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#ReferredEmail#', ISNULL(@ReferredEmail, ''));              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#ReferredPhone#', ISNULL(@ReferredPhone, ''));              
						     SET @EmailTemplate = REPLACE(@EmailTemplate, '#ReferredRelationship#', ISNULL(@ReferredRelationship, ''));              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#ReferredClient#', ISNULL(@RClientName, ''));              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#IsRCIEmployee#', ISNULL(@IsRCIEmployee, ''));              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#RequirementCode#', ISNULL(@RRequirementCode, ''));              
                             ----user sign replace               
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#ExtNo#', 'Ext:'+ISNULL(@Ext, ''));              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#UserEmail#', ISNULL(@CurrentUserEmail, ''));              
                             SET @EmailTemplate = REPLACE(@EmailTemplate, '#UserName#', ISNULL(@CurrentUserName, ''));              
                             ----==============set subject based on resume status======================-              
                             ----========set email to and cc based on resume status==================---              
                             SET @EmailTo = 'hr@rangam.com;payroll@rangam.com';              
                             DECLARE @IID INT= 0;              
                             SET @FromEmailID = ISNULL(@FromEmailID, 1);              
                             EXEC Beta_usp_IU_EmailNotificationToUser              
                                  @EmailTo,              
                                  'error.sourcepros@rangam.com',              
                                  NULL,              
                                  'Candidate Referral When Hired',              
                                  @EmailTemplate,              
                                  @FromEmailID,              
          @UserID,              
                                  @CompanyID,              
                                  @IID OUTPUT;              
                         END;              
                 END;              
             IF @MailType = 3 --OFFER ACCPETED EMAIL TO USER              
                 BEGIN              
                     SELECT @EmailBody = ViewContent              
                     FROM ViewMaster WITH (NOLOCK)              
                     WHERE ViewPath = '/Views/MailTemplate/InternalOfferAccpetedHiredNotification.cshtml'              
                           AND CompanyID = @CompanyID;              
                     SELECT @CandidateID = s.CandidateID,              
                            @CandidateName = ISNULL(NULLIF(CONCAT(CC.FirstName, ' ', NULLIF(CONCAT(CC.LastName, ' '), ' ')), ''), CC.Email),              
                            @MobilePhone = ISNULL(STUFF(STUFF(CC.Mobile, 4, 0, '-'), 8, 0, '-'), ''),              
                            @HomePhone = ISNULL(STUFF(STUFF(CC.Home, 4, 0, '-'), 8, 0, '-'), ''),              
                            @WorkPhone = ISNULL(STUFF(STUFF(cc.Work, 4, 0, '-'), 8, 0, '-'), ''),              
                            @CandidateEmail = ISNULL(CC.Email, ''),              
                            @ClientName = ISNULL(CM.ClientName, ''),              
                            @RequirementDuration = ISNULL(RM.RequirementDuration, ''),              
                            @RequirementCode = ISNULL(RM.RequirementCode, ''),              
                            @RequirementJobTitle = ISNULL(JTM.JobTitleText, ''),              
                            @JobDesc = ISNULL(RM.RequirementJobDescription, ''),              
       @RequirementAddress = CASE              
                                                      WHEN RM.IsRemoteLocation = 1              
                                                      THEN 'Remote'              
                                                      ELSE AD.FullAddress              
                                                  END,              
               @RequirementID = RM.RequirementID,             
      @Skills = (                                         SELECT STRING_AGG(SkillName, ',')                       
   FROM AIDataLake.dbo.SkillsMetaData SM                      
       
   WHERE SM.RequirementsMetaDataID = (                   
   SELECT RequirementsMetaDataID    
      
        
                     FROM AIDataLake.dbo.RequirementsMetaData RMD                     
  WHERE RMD.RequirementID = RM.RequirementID                    )             
  AND SM.SkillType IN ('Must-Have', 'Technical Skills')                 ),   --CABID:10893           
          
         --                   @Skills =              
         --(              
         -- SELECT CONCAT(MandatorySkill1, ',', MandatorySkill2, ',', MandatorySkill3, ',', MandatorySkill4)              
         -- FROM RequirementSkill RS WITH (NOLOCK)              
         -- WHERE RS.RequirementID = RM.RequirementID              
         --),                  
       @currency = ISNULL(cms.CurrencySymbol,'$'),      
                            @Subject = 'Hiring Confirmation - '+ISNULL(NULLIF(CONCAT(CC.FirstName, ' ', NULLIF(CONCAT(CC.LastName, ' '), ' ')), ''), CC.Email)+' - '+ISNULL(RM.RequirementCode, ''),              
                            @BillRate = @currency+LTRIM(RTRIM(CONVERT( VARCHAR(20), (ISNULL(OAM.BillRateFromClient, 0))))),              
                            @PayRate = @currency+LTRIM(RTRIM(CONVERT(  VARCHAR(20), (ISNULL(OAM.PayRateToCandidate, 0))))),              
                            @PayRateType = ISNULL(PTM.PayRateTypeText, ''),              
                            @VMSName = ISNULL(CVMS.ClientContactName, ''),              
                            @ClientID = CM.ClientID,              
       @ClientHiringManagerName=CHM.ClientHiringManagerName,              
       @ProjectStartDate=Convert(varchar(12),OfferAcceptedStartDate,101)              
                     FROM Selection s WITH (NOLOCK)              
                          INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID              
                          INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = s.SelectionID              
                          INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID              
                          INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAm.OfferAcceptedID = OAT.OfferAcceptedID              
                          INNER JOIN PayRateTypeMaster PTM WITH (NOLOCK) ON PTM.PayRateTypeID = OAM.PayRateTypeID              
                          INNER JOIN CandidateMaster CC WITH (NOLOCK) ON CC.CandidateID = S.CandidateID              
                          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID              
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID              
                          INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID              
                          LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID              
                          LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager              
                          LEFT JOIN RequirementVMSManager RVMS WITH (NOLOCK) ON RVMS.RequirementID = RM.RequirementID              
                          LEFT JOIN ClientContactTxn CVMS WITH (NOLOCK) ON CVMS.ClientContactTxnID = RVMS.ClientContactTxnID              
        LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID              
                          LEFT JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID              
        LEFT JOIN (SELECT RequirementID,max(ClientHiringManagerID) as ClientHiringManagerID FROM RequirementHiringManagertxn WITH(NOLOCK)              
        GROUP BY RequirementID              
       )HiringManager ON HiringManager.RequirementID=RM.RequirementID              
       LEFT JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID=HiringManager.ClientHiringManagerID      
    LEFT JOIN CurrencyMaster cms WITH(NOLOCK) ON cms.CountryID=rm.CountryID      
                     WHERE s.SelectionID = @SelectionID              
                           AND MS.ActionTaken = 7              
                           AND SS.ActionID = 7              
                           AND ss.CompanyID = @CompanyID;              
                     IF(@EmailBody IS NOT NULL)              
                         BEGIN              
                             DECLARE @EmailOffer NVARCHAR(MAX);              
                             SET @EmailOffer = @EmailBody;              
        SET @EmailOffer = REPLACE(@EmailOffer, '#CandidateID#', ISNULL(STR(@CandidateID), ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#CandidateName#', ISNULL(@CandidateName, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#Email#', ISNULL(@CandidateEmail, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#HomePhone#', ISNULL(@HomePhone, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#Mobile#', ISNULL(@MobilePhone, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#WorkPhone#', ISNULL(@WorkPhone, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#JobCode#', ISNULL(@RequirementCode, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#JobTitle#', ISNULL(@RequirementJobTitle, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#Client#', ISNULL(@ClientName, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#Duration#', ISNULL(@RequirementDuration, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#Skills#', ISNULL(@Skills, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#JobDescription#', ISNULL(@JobDesc, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#BillRate#', ISNULL(@BillRate, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#PayRate#', ISNULL(@PayRate, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#PayRateType#', ISNULL(@PayRateType, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#VMName#', ISNULL(@VMSName, ''));              
              
                             ----user sign replace               
                             SET @EmailOffer = REPLACE(@EmailOffer, '#ExtNo#', 'Ext:'+ISNULL(@Ext, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#UserEmail#', ISNULL(@CurrentUserEmail, ''));              
                             SET @EmailOffer = REPLACE(@EmailOffer, '#UserName#', ISNULL(@CurrentUserName, ''));              
                             ----==============set subject based on resume status======================-              
                             ----========set email to and cc based on resume status==================---              
                             DECLARE @EmailCC VARCHAR(500);              
                             DECLARE @EOID INT= 0;              
                             SELECT @EmailTo = keyValue              
                             FROM AppConfig WITH (NOLOCK)              
                             WHERE KeyText = 'RCI.Common.HR'              
                                   AND CompanyID = @CompanyID;              
                                           
        SELECT @EmailCC = keyValue              
                             FROM AppConfig WITH (NOLOCK)              
                             WHERE KeyText = 'Notification.Hired.OfferAccpeted.CC'              
                    AND CompanyID = @CompanyID;              
              
                             SET @FromEmailID = ISNULL(@FromEmailID, 22);              
              
                             IF(@ClientID = 110)              
                                 BEGIN              
                                     SET @EmailCC = NULL;              
              
          SELECT @EmailTo = keyValue              
          FROM AppConfig WITH (NOLOCK)              
          WHERE KeyText = 'Notification.InHouse.CC'              
                                   AND CompanyID = @CompanyID;              
                                 END;              
                             EXEC Beta_usp_IU_EmailNotificationToUser              
                                  @EmailTo,              
                                  'error.sourcepros@rangam.com',         
                                  @EmailCC,              
                                  @Subject,              
                                  @EmailOffer,              
                                  @FromEmailID,              
                                  @UserID,              
                                  @CompanyID,              
                                  @EOID OUTPUT;              
                     
       IF(@ClientID=110)--Inhouse then notification to system admin for new hired               
        BEGIN               
         SET @EmailOffer=NULL;              
                       
         SELECT @EmailTo = keyValue              
         FROM AppConfig WITH (NOLOCK)              
         WHERE KeyText = 'HiringConfimation.Internal.EmaiCC'              
          AND CompanyID = @CompanyID;              
                       
         SELECT @EmailOffer = ViewContent              
           FROM ViewMaster WITH (NOLOCK)              
           WHERE ViewPath = '/Views/MailTemplate/InternalOfferAccpetedHiredNotificationToSystemAdmin.cshtml'              
AND CompanyID = @CompanyID;              
                       
         IF(@EmailOffer IS NOT NULL)               
          BEGIN                       
            SET @EmailOffer = REPLACE(@EmailOffer, '#CandidateID#', ISNULL(STR(@CandidateID), ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#CandidateName#', ISNULL(@CandidateName, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#Email#', ISNULL(@CandidateEmail, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#HomePhone#', ISNULL(@HomePhone, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#Mobile#', ISNULL(@MobilePhone, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#WorkPhone#', ISNULL(@WorkPhone, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#JobCode#', ISNULL(@RequirementCode, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#JobTitle#', ISNULL(@RequirementJobTitle, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#Client#', ISNULL(@ClientName, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#Duration#', ISNULL(@RequirementDuration, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#Skills#', ISNULL(@Skills, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#JobDescription#', ISNULL(@JobDesc, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#VMName#', ISNULL(@VMSName, ''));              
            ----user sign replace               
            SET @EmailOffer = REPLACE(@EmailOffer, '#ExtNo#', 'Ext:'+ISNULL(@Ext, ''));              
           SET @EmailOffer = REPLACE(@EmailOffer, '#UserEmail#', ISNULL(@CurrentUserEmail, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#UserName#', ISNULL(@CurrentUserName, ''));              
                          
            SET @EmailOffer = REPLACE(@EmailOffer, '#Location#', ISNULL(@RequirementAddress, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#HiringManager#', ISNULL(@ClientHiringManagerName, ''));              
            SET @EmailOffer = REPLACE(@EmailOffer, '#ProjectStartDate#', ISNULL(@ProjectStartDate, ''));              
                          
              
            EXEC Beta_usp_IU_EmailNotificationToUser              
             @EmailTo,              
             'error.sourcepros@rangam.com',              
             NULL,              
             @Subject,              
             @EmailOffer,              
             @FromEmailID,              
             @UserID,              
             @CompanyID,              
             @EOID OUTPUT;              
          END              
        END              
                         END;              
                 END;              
             SET NOCOUNT OFF;              
         END TRY              
         BEGIN CATCH              
             EXEC uspErrorHandling;              
         END CATCH              
     END

GO

