CREATE PROCEDURE [dbo].[Beta_usp_Get_SMSCompose_ByCandidate]          
/******************************************************************************************            
** Name:         Beta_usp_Get_SMSCompose_ByCandidate            
** Created By:   Abhishek thakur            
** Created Date: 2025-07-07            
** Purpose:      To retrieve and construct SMS message templates for a candidate based on             
**               selection ID, requirement, interview details, and survey information.            
**               It returns composed SMS text, job, and interview metadata to populate            
**               templates dynamically.            
**                  
        
          
EXEC [dbo].[Beta_usp_Get_SMSCompose_ByCandidate]          
    @CompanyID = 1,          
    @CandidateID =2789791 ,            -- Replace with actual CandidateID          
    @UserID = 1586,                  -- Replace with actual UserID          
    @TemplateType = 'Job Application Acknowled',                -- Example: TemplateID from TemplateMaster          
    @RequirementID = NULL,          -- Optional if SelectionID can resolve it          
    @SurveyType = '',  -- Or 'Interview', depending on use case          
    @SelectionID = 0;        -- Replace with actual SelectionID        
        
        
             
exec Beta_usp_Get_SMSCompose_ByCandidate         
    @CompanyID=1,        
    @CandidateID=1162,        
    @UserID=1162,        
    @TemplateType=N'Job Application Acknowled',        
    @RequirementID=129647,        
    @SurveyType=NULL,        
    @SelectionID=NULL        
          
Change History
Srno        UpdatedON       updatedBy       Desc
1           17-Oct-2025     Sandip Patel    Added withNolock and Rangamworks Candidate excluded from fetched list 

******************************************************************************************/           
(          
    @CompanyID        TINYINT,          
    @CandidateID      INT = 0,          
    @UserID           INT = 0,          
    @TemplateType     NVARCHAR(50) = NULL,          
    @RequirementID    INT = NULL,          
    @SurveyType       NVARCHAR(50) = NULL,          
    @SelectionID      INT = NULL          
)          
AS          
BEGIN          
    SET NOCOUNT ON;          
    BEGIN TRY          
        -- Variable declarations          
        DECLARE          
            @ResolvedTemplateID      INT,          
            @Template                NVARCHAR(MAX),          
            @CName                   VARCHAR(50) = '',          
            @JobTitleText            VARCHAR(100) = '',          
            @CityName                VARCHAR(50) = '',          
            @RequirementCode         VARCHAR(100) = '',          
            @ClientID                INT = NULL,          
            @SurveyMasterID          INT = NULL,          
            @SurveyMemberTypeID      INT = NULL,          
            @SiteUrl                 VARCHAR(500) = NULL,          
            @SurveyUrl               NVARCHAR(MAX) = NULL,          
            @QS                      NVARCHAR(500) = NULL,          
            @Encoded                 NVARCHAR(500) = NULL,          
            @InterviewType           VARCHAR(10) = '',          
            @InterviewDate           VARCHAR(50) = '',          
            @AMName                  VARCHAR(100) = '',          
            @AMExt                   VARCHAR(10) = '',          
            @TRExt                   VARCHAR(10) = '',          
            @CompanyName             VARCHAR(100) = '',          
            @ProspectiveID           INT = NULL,          
            @VendorID                INT = NULL,          
            @TalentChannelID         VARCHAR(1) = NULL,          
            @FinalSiteUrl            NVARCHAR(MAX),          
            @EmploymentStartDate     DATE = NULL,          
            @VideoLink               NVARCHAR(MAX) = NULL,          
            @InterviewLocation       NVARCHAR(300) = NULL;          
          
        -- Get Company Name          
        SELECT @CompanyName = CompanyName          
        FROM CompanyMaster WITH(NOLOCK)         
        WHERE CompanyID = @CompanyID;          
          
        -- Resolve CandidateID via SelectionID if needed          
        IF (@CandidateID = 0 OR @CandidateID IS NULL) AND @SelectionID IS NOT NULL          
        BEGIN          
            SELECT TOP 1 @CandidateID = CandidateID          
            FROM Selection  WITH(NOLOCK)          
            WHERE SelectionID = @SelectionID AND CompanyID = @CompanyID;          
        END          
          
        -- Employment Start Date          
        SELECT TOP 1          
               @EmploymentStartDate =   CAST(ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE)    
        FROM Selection S  WITH(NOLOCK)          
        JOIN MultipleSelection MS  WITH(NOLOCK) ON S.SelectionID = MS.SelectionID          
        JOIN OfferAcceptedTxn OAT  WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID          
        JOIN OfferAcceptedMaster OAM  WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID          
        JOIN EmploymentOfferAcceptedTXN EOATXN  WITH(NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID          
        LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID          
        WHERE MS.ActionTaken = 7          
          AND S.SelectionID = @SelectionID          
          --AND OAM.HiringStatusID = 1;  -- (In-Onboarding)    
            --AND OAM.HiringStatusID = 2;  -- (Hired)    
            --AND OAM.HiringStatusID = 3;  -- (Not hired)    
            -- Interview Location          
        IF @SelectionID IS NOT NULL          
        BEGIN          
            SELECT TOP 1          
                @InterviewLocation =          
                    ISNULL(LTRIM(RTRIM(AD.Address1)), '') +          
                    CASE WHEN AD.Address2 <> '' THEN ', ' + LTRIM(RTRIM(AD.Address2)) ELSE '' END +          
                CASE WHEN AD.CityName IS NOT NULL THEN ', ' + AD.CityName ELSE '' END +          
                    CASE WHEN AD.StateName IS NOT NULL THEN ', ' + AD.StateName ELSE '' END +          
                    CASE WHEN AD.ZipCode IS NOT NULL THEN ' - ' + AD.ZipCode ELSE '' END          
            FROM Selection S  WITH(NOLOCK)          
            LEFT JOIN RequirementLocation RL  WITH(NOLOCK) ON RL.RequirementID = S.RequirementID          
            LEFT JOIN Beta_vw_AddressDetail AD  WITH(NOLOCK) ON AD.AddressID = RL.AddressID          
            WHERE S.SelectionID = @SelectionID AND S.CompanyID = @CompanyID;          
        END          
          
        -- Fallback for RequirementID & Code          
        IF (@RequirementID IS NULL OR @RequirementID = 0)          
        BEGIN          
            SELECT TOP 1          
                @RequirementID = ISNULL(S.RequirementID, RM.RequirementID),          
                @RequirementCode = ISNULL(RM.RequirementCode, ''),          
                @SelectionID = S.SelectionID          
            FROM Selection S  WITH(NOLOCK)          
                LEFT JOIN RequirementMaster RM  WITH(NOLOCK) ON RM.RequirementID = S.RequirementID          
            WHERE S.CandidateID = @CandidateID AND S.CompanyID = @CompanyID AND ISNULL(S.RequirementID, 0) > 0          
            ORDER BY S.SelectionID DESC;          
          
            IF (@RequirementID IS NULL OR @RequirementID = 0)          
            BEGIN          
                SELECT TOP 1          
                    @RequirementID = RequirementID,          
                    @RequirementCode = RequirementCode          
                FROM RequirementMaster  WITH(NOLOCK)          
                ORDER BY RequirementID DESC;          
            END          
        END          
          
        -- Video Link          
        IF @SelectionID IS NOT NULL          
        BEGIN          
            SELECT TOP 1 @VideoLink = IM.VideoLinks          
            FROM MultipleSelection MS  WITH(NOLOCK)          
            JOIN InterviewTXN ITXN  WITH(NOLOCK) ON ITXN.MultipleSelectionID = MS.MultipleSelectionID          
            JOIN InterviewMaster IM  WITH(NOLOCK) ON IM.InterviewID = ITXN.InterviewID          
            WHERE MS.SelectionID = @SelectionID AND IM.VideoLinks IS NOT NULL          
            ORDER BY IM.InterviewID DESC;          
        END          
          
        -- Candidate & Job details          
        SELECT TOP 1          
            @CName = ISNULL(CM.FirstName, ''),          
            @JobTitleText = ISNULL(JTM.JobTitleText, ''),          
            @CityName = CASE WHEN RM.IsRemoteLocation = 1 THEN 'Remote Location' ELSE ISNULL(AM.CityName, '') END,          
            @RequirementCode = ISNULL(RM.RequirementCode, ''),          
            @ClientID = RM.ClientID          
        FROM Beta_vw_Candidate_All_Detail CM  WITH(NOLOCK)          
        LEFT JOIN Selection S  WITH(NOLOCK) ON S.CandidateID = CM.CandidateID AND S.CompanyID = @CompanyID          
        LEFT JOIN RequirementMaster RM  WITH(NOLOCK) ON RM.RequirementID = @RequirementID          
        LEFT JOIN JobTitleMaster JTM  WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID          
        LEFT JOIN RequirementLocation RL  WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID          
        LEFT JOIN Beta_vw_AddressDetail AM  WITH(NOLOCK) ON AM.AddressID = RL.AddressID          
        WHERE CM.CandidateID = @CandidateID;          
          
        -- Interview & Recruiter details          
IF @SelectionID IS NOT NULL          
        BEGIN          
            SELECT TOP 1          
                @InterviewType = CASE IM.InterviewAppeal WHEN 1 THEN 'f2f' WHEN 2 THEN 'phone' ELSE '' END,          
                @InterviewDate = FORMAT(IM.InterviewDateTime, 'MM/dd/yyyy hh:mm tt'),          
                @AMName = LEFT(ISNULL(UM.DisplayUserName + ' ', ''), CHARINDEX(' ', ISNULL(UM.DisplayUserName + ' ', '')) - 1),          
                @AMExt = ISNULL(UM.Extension, '')          
            FROM MultipleSelection MS  WITH(NOLOCK)          
            JOIN InterviewTXN ITXN  WITH(NOLOCK) ON ITXN.MultipleSelectionID = MS.MultipleSelectionID          
            JOIN InterviewMaster IM  WITH(NOLOCK) ON IM.InterviewID = ITXN.InterviewID          
            JOIN RequirementUserTxn RUT  WITH(NOLOCK) ON RUT.RequirementID = @RequirementID          
            JOIN UserMaster UM  WITH(NOLOCK) ON UM.UserID = RUT.AccountManager          
            WHERE MS.SelectionID = @SelectionID AND MS.ActionTaken IN (2,5);          
          
            SELECT TOP 1          
                @ProspectiveID = PTXN.ProspectiveID,          
                @VendorID = PV.VendorID          
            FROM MultipleSelection MS  WITH(NOLOCK)          
            LEFT JOIN ProspectiveTXN PTXN  WITH(NOLOCK) ON PTXN.MultipleSelectionID = MS.MultipleSelectionID          
            LEFT JOIN ProspectiveVendor PV  WITH(NOLOCK) ON PV.ProspectiveID = PTXN.ProspectiveID          
            WHERE MS.SelectionID = @SelectionID AND MS.ActionTaken IN (2,5);          
        END          
          
        ---- Recruiter extension          
        --SELECT @TRExt = Extension          
        --FROM UserMaster          
        --WHERE UserID = @UserID;          
          
        -- Talent channel          
        SELECT @TalentChannelID = CASE WHEN @CompanyID = 1          
                                      THEN (SELECT KeyValue FROM AppConfig  WITH(NOLOCK)  WHERE KeyText = 'TalentChannelID.SourcePros' AND CompanyID = @CompanyID)          
                                      ELSE (SELECT KeyValue FROM AppConfig  WITH(NOLOCK)  WHERE KeyText = 'TalentChannelID.SourceAbled' AND CompanyID = @CompanyID)          
                                  END;          
          
        -- Survey URL logic          
        IF @SurveyType IS NOT NULL AND @TemplateType IS NOT NULL          
        BEGIN          
            SELECT @SurveyMasterID = KeyValue          
            FROM AppConfig  WITH(NOLOCK)          
            WHERE KeyText = CASE @SurveyType          
                                WHEN 'OfferAccepted' THEN 'Survey.OfferAccepted'          
                                WHEN 'Interview' THEN 'Survey.Interview'          
                                ELSE NULL          
                            END          
            AND CompanyID = @CompanyID;          
          
            SELECT @SurveyMemberTypeID = SurveyMemberTypeID          
            FROM SurveyMemberType  WITH(NOLOCK)          
            WHERE SurveyMemberTypeName = 'Candidate';          
          
            SELECT @SiteUrl = KeyValue          
            FROM AppConfig  WITH(NOLOCK)          
            WHERE KeyText = 'SiteURL.CRA.Rangam' AND CompanyID = @CompanyID;          
          
            IF @SurveyMasterID IS NOT NULL AND @SelectionID IS NOT NULL          
            BEGIN          
                SET @QS = 'sID=' + LTRIM(STR(@SelectionID)) +          
                          '&smID=' + LTRIM(STR(@SurveyMasterID)) +          
                          '&mtID=' + LTRIM(STR(@SurveyMemberTypeID)) +          
                          '&uID=' + LTRIM(STR(@UserID));          
          
                SELECT @Encoded = dbo.UrlEncode(dbo.AESEncrypt(@QS));          
          
                SET @SurveyUrl = @SiteUrl + 'Survey/question?sp=' + @Encoded;          
            END          
        END          
        -- **Dynamic Template resolution by TemplateType**          
        IF @TemplateType IS NOT NULL          
        BEGIN          
            SELECT TOP 1          
                @ResolvedTemplateID = TemplateTypeID,          
                @Template = TemplateFile          
            FROM TemplateMaster  WITH(NOLOCK)          
            WHERE TemplateTitle = @TemplateType 
			--AND IsTemplateActive = 1;          
          
            IF @Template IS NOT NULL          
            BEGIN          
                -- Replace placeholders          
                SET @Template = REPLACE(@Template, '#CandidateName#',   @CName);          
                SET @Template = REPLACE(@Template, '#JobTitle#',        @JobTitleText);          
                SET @Template = REPLACE(@Template, '#Location#',        @CityName);          
                SET @Template = REPLACE(@Template, '#interviewtype#',   @InterviewType);          
                SET @Template = REPLACE(@Template, '#interviewdate#',   @InterviewDate);          
                SET @Template = REPLACE(@Template, '#AMName#',          @AMName);          
                SET @Template = REPLACE(@Template, '#AMExt#',           @AMExt);          
                --SET @Template = REPLACE(@Template, '#TRExt#',           @TRExt);          
                SET @Template = REPLACE(@Template, '#CompanyName#',     @CompanyName);          
                --IF @SurveyUrl IS NOT NULL          
                --    SET @Template = REPLACE(@Template, '#SurveyLink#', @SurveyUrl);          
            END          
        END          
          
        -- **Dynamic URL generation based on TemplateType**          
        IF @TemplateType = 'AgreementRequest'          
        BEGIN          
            SELECT @SiteUrl = KeyValue          
            FROM AppConfig          
            WHERE KeyText = 'SiteURL.CRA.Rangam' AND CompanyID = @CompanyID;          
          
            SET @FinalSiteUrl =          
                CASE @ClientID          
                    WHEN 236 THEN @SiteUrl + 'Acknowledge/consent'          
                    WHEN 29 THEN @SiteUrl + 'Acknowledge/frontier'          
                    WHEN 234 THEN @SiteUrl + 'Acknowledge/commonwealthpa'          
                    WHEN 270 THEN @SiteUrl + 'Acknowledge/intel'          
                    WHEN 255 THEN @SiteUrl + 'Acknowledge/ProcterGamble'          
                    ELSE @SiteUrl + 'Acknowledge/cra'          
                END          
                + '?sp=' + dbo.UrlEncode(          
                    dbo.AESEncrypt(          
                        'sID=' + LTRIM(STR(@SelectionID)) +          
                        '&pID=' + LTRIM(STR(@ProspectiveID)) +          
                        ISNULL('&vID=' + LTRIM(STR(@VendorID)), '')          
                    )          
                );          
        END          
        ELSE IF @TemplateType = 'Reference Request SMS'          
        BEGIN          
            SELECT @FinalSiteUrl = KeyValue          
            FROM AppConfig  WITH(NOLOCK)          
            WHERE KeyText = 'TalentArbor.SiteUrl' AND CompanyID = @CompanyID;          
          
            SET @FinalSiteUrl = @FinalSiteUrl + 'job-seeker/profile/details';          
        END          
        ELSE IF @TemplateType = 'RejectORNotSubmitted'          
        BEGIN          
            SELECT @FinalSiteUrl = KeyValue          
            FROM AppConfig  WITH(NOLOCK)          
            WHERE KeyText = 'TalentArbor.SiteUrl' AND CompanyID = @CompanyID;          
          
            SET @FinalSiteUrl = @FinalSiteUrl + 'job-seeker';          
        END          
        ELSE IF @TemplateType = 'Job Application Acknowled'          
        BEGIN          
            SELECT @SiteUrl = KeyValue          
            FROM AppConfig  WITH(NOLOCK)          
            WHERE KeyText = 'TalentArbor.SiteUrl' AND CompanyID = @CompanyID;          
          
            SET @FinalSiteUrl = @SiteUrl + 'JobSeeker/SearchJob';          
        END          
        ELSE          
        BEGIN          
            SELECT @SiteUrl = KeyValue          
            FROM AppConfig  WITH(NOLOCK)          
            WHERE KeyText = 'TalentArbor.SiteUrl' AND CompanyID = @CompanyID;          
          
            SET @FinalSiteUrl = @SiteUrl          
                + 'job/details/' + LTRIM(STR(@RequirementID))          
                + '/' + @TalentChannelID          
                + '/' + CAST(@ClientID AS VARCHAR(10))          
                + '/' + LOWER(          
                    REPLACE(REPLACE(REPLACE(REPLACE(          
                        ISNULL(@JobTitleText, '') + '-' + ISNULL(@CityName, ''),          
                        ' ', '-'), '/', '-'), ',', '-'), '.', '-')          
                );          
        END          
          
        -- Return final data          
        SELECT          
            @SelectionID            AS SelectionID,          
            @CandidateID            AS CandidateID,          
            @RequirementID          AS RequirementID,          
            @RequirementCode        AS RequirementCode,          
            CM.Home, CM.Work, CM.Mobile,          
            @ClientID               AS ClientID,          
            SMSBody                 = @Template,          
            @UserID                 AS UserID,          
            @CompanyID              AS CompanyID,          
            SiteUrl                 = @FinalSiteUrl,          
            @EmploymentStartDate    AS EmploymentStartDate,          
            @VideoLink              AS VideoLinks,          
            @SurveyUrl              AS SurveyLink,          
            @InterviewLocation      AS InterviewLocation          
        FROM [dbo].[vw_CandidateBasicSearch]  CM   WITH(NOLOCK)          
        WHERE CM.CandidateID = @CandidateID
                -----AND NOT EXISTS(Select 1 FROM CandidateRangamworksTxn RWCM WITH(NOLOCK) WHERE RWCM.CandidateID = CM.CandidateID)
                AND EXISTS(Select 1 FROM CandidateMaster RWCM WITH(NOLOCK) WHERE RWCM.CandidateID = CM.CandidateID and RWCM.LinkID IS NULL);          
          
        SET NOCOUNT OFF;          
    END TRY          
    BEGIN CATCH          
        EXEC dbo.uspErrorHandling;          
    END CATCH          
END;

GO

