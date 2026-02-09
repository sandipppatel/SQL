CREATE PROCEDURE [dbo].[Beta_usp_Get_SMSCompose]
---- =============================================      
---- Author  : Haresh Kyada      
---- Create date : 11-15-2018      
---- Description : Get SMS Text Actionwise.      
---- Parameters : Exec [Beta_usp_Get_SMSCompose] 1,4445531,5,1081      
---- ============================================= 
--Srno			UpdatedBy				UpadatedOn					Comment
--1.			Brijesh					04/07/2025					SMS service
--declare
@CompanyID TINYINT = 1     
,@SelectionID INT= 0
,@ActionID INT = 0
,@UserID INT= 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        DECLARE 
            @ParentCompanyID INT,
            @CheckCRA BIT = 1,
            @ActionDescription VARCHAR(500),
            @TREXT VARCHAR(5),
            @TalentChannelID VARCHAR(1),
            @TalonAccount INT,
            @SiteUrl VARCHAR(500),
            @ClientAccountTypeID INT;

        -- Load all AppConfig values at once
        DECLARE @AppConfig TABLE (KeyText VARCHAR(100), KeyValue VARCHAR(500));
        INSERT INTO @AppConfig
        SELECT KeyText, KeyValue FROM AppConfig WITH (NOLOCK)
        WHERE 
            KeyText IN (
                'RCI.ParentCompany', 'CRA.FromPage', 'TalentArbor.SiteUrl',
                'TalentChannelID.SourcePros', 'TalentChannelID.SourceAbled',
                'Client.AccountType.Talon', 'SiteURL.CRA.Talon', 'SiteURL.CRA.Rangam'
            );

			SELECT 
				@ParentCompanyID = MAX(CASE WHEN KeyText = 'RCI.ParentCompany' THEN KeyValue END),
				@TalonAccount    = MAX(CASE WHEN KeyText = 'Client.AccountType.Talon' THEN KeyValue END)
				FROM @AppConfig;
  

        SELECT @CheckCRA = CASE 
            WHEN MAX(CASE WHEN KeyText = 'CRA.FromPage' THEN KeyValue END) = 'false' THEN 0 
            ELSE 1 
        END FROM @AppConfig;

        -- Action Description
        SELECT @ActionDescription = ActionDescription 
        FROM ActionMaster WITH(NOLOCK) WHERE ActionID = @ActionID;

        -- TREXT
        SELECT @TREXT = Extension 
        FROM UserMaster WITH(NOLOCK) WHERE UserID = @UserID;

		 -- Determine final Site URL based on CRA/Talon
       SELECT @SiteUrl = 
		 CASE 
		     WHEN @ActionID = 2 AND @CheckCRA = 0 AND @ClientAccountTypeID = @TalonAccount 
		         THEN (SELECT TOP 1 KeyValue FROM @AppConfig WHERE KeyText = 'SiteURL.CRA.Talon')
		     WHEN @ActionID = 2 AND @CheckCRA = 0 
		         THEN (SELECT TOP 1 KeyValue FROM @AppConfig WHERE KeyText = 'SiteURL.CRA.Rangam')
		     ELSE (SELECT TOP 1 KeyValue FROM @AppConfig WHERE KeyText = 'TalentArbor.SiteUrl')
		 END;


        SELECT @TalentChannelID = 
            CASE WHEN @CompanyID = 1 
                THEN (SELECT KeyValue FROM @AppConfig WHERE KeyText = 'TalentChannelID.SourcePros')
                ELSE (SELECT KeyValue FROM @AppConfig WHERE KeyText = 'TalentChannelID.SourceAbled')
            END;

        -- Get details in one query
        ;WITH Detail AS (
            SELECT
                S.SelectionID, S.RequirementID, S.CandidateID,
                CM.FirstName AS CandidateName,
                JTM.JobTitleText,
                RL.City,
                RL.StateShortName,
                RL.CountryShortName,
                CASE WHEN RM.IsRemoteLocation = 1 THEN 'Remote Location' ELSE RL.City END AS CityName,
                RM.ClientID, RM.RequirementCode,
                AM.DisplayUserName,
                AM.Extension AS AMExt,
                IM.InterviewAppeal,
                IM.InterviewDateTime,
                PM.ProspectiveID,
                PV.VendorID
            FROM Selection S
            INNER JOIN Beta_vw_Candidate_All_Detail CM ON CM.CandidateID = S.CandidateID
            INNER JOIN RequirementMaster RM ON RM.RequirementID = S.RequirementID
            INNER JOIN JobTitleMaster JTM ON JTM.JobTitleID = RM.JobTitleID
            LEFT JOIN vw_RequirementLocation RL ON RL.RequirementID = RM.RequirementID
            LEFT JOIN RequirementUserTxn RUT ON RM.RequirementID = RUT.RequirementID
            LEFT JOIN UserMaster AM ON AM.UserID = RUT.AccountManager
            LEFT JOIN MultipleSelection MS ON MS.SelectionID = S.SelectionID AND MS.ActionTaken IN (2, 5)
            LEFT JOIN InterviewTXN ITXN ON ITXN.MultipleSelectionID = MS.MultipleSelectionID
            LEFT JOIN InterviewMaster IM ON IM.InterviewID = ITXN.InterviewID
            LEFT JOIN ProspectiveTXN PTXN ON PTXN.MultipleSelectionID = MS.MultipleSelectionID
            LEFT JOIN ProspectiveMaster PM ON PM.ProspectiveID = PTXN.ProspectiveID
            LEFT JOIN ProspectiveVendor PV ON PV.ProspectiveID = PTXN.ProspectiveID
            WHERE S.CompanyID = @CompanyID AND S.SelectionID = @SelectionID
        )
        SELECT 
            SiteUrl = 
                CASE 
                    WHEN @ActionID = 2 THEN
                        -- CRA acknowledgment logic
                        (SELECT 
                            CASE D.ClientID
                                WHEN 236 THEN @SiteUrl + 'Acknowledge/consent'
                                WHEN 29 THEN @SiteUrl + 'Acknowledge/frontier'
                                WHEN 234 THEN @SiteUrl + 'Acknowledge/commonwealthpa'
                                WHEN 270 THEN @SiteUrl + 'Acknowledge/intel'
                                WHEN 255 THEN @SiteUrl + 'Acknowledge/ProcterGamble'
                                ELSE @SiteUrl + 'Acknowledge/cra'
                            END
                            + '?sp=' + dbo.UrlEncode(
                                dbo.AESEncrypt('sID=' + LTRIM(STR(D.SelectionID)) + 
                                               '&pID=' + LTRIM(STR(D.ProspectiveID)) +
                                               ISNULL('&vID=' + LTRIM(STR(D.VendorID)), '')
                                )
                            )
                        )
                    ELSE
                        @SiteUrl + 'job/details/' + 
                        LTRIM(STR(D.RequirementID)) + '/' +
                        @TalentChannelID + '/' + 
                        CAST(D.ClientID AS VARCHAR(10)) + '/' + 
                        LOWER(REPLACE(REPLACE(REPLACE(REPLACE(
                            ISNULL(D.JobTitleText, '') + '-' + ISNULL(D.City, '') + '-' + ISNULL(D.StateShortName, '') + '-' + ISNULL(D.CountryShortName, ''),
                            ' ', '-'), '/', '-'), ',', '-'), '.', '-'))
                END,
            D.SelectionID,
            D.CandidateID,
            D.RequirementID,
            D.RequirementCode,
            SMSBody = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
                @ActionDescription,
                '#name#', ISNULL(D.CandidateName, '')),
                '#interviewtype#', CASE D.InterviewAppeal WHEN 1 THEN 'f2f' WHEN 2 THEN 'phone' ELSE '' END),
                '#interviewdate#', ISNULL(FORMAT(D.InterviewDateTime, 'MM/dd/yyyy hh:mm tt'), '')),
                '#jobtitle#', ISNULL(D.JobTitleText, '')),
                '#reqlocation#', ISNULL(D.CityName, '')),
                '#AMName#', LEFT(ISNULL(D.DisplayUserName + ' ', ''), CHARINDEX(' ', ISNULL(D.DisplayUserName + ' ', '')) - 1)),
                '#AMExt#', ISNULL(D.AMExt, '')),
                '#TRExt#', ISNULL(@TREXT, '')),
            CM.Home, CM.Work, CM.Mobile,
            D.ClientID,
            D.ProspectiveID,
            D.VendorID,
            ActionID = @ActionID,
            UserID = @UserID,
            CompanyID = @CompanyID
        FROM Detail D
        INNER JOIN Beta_vw_Candidate_All_Detail CM ON CM.CandidateID = D.CandidateID;

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH
END

GO

