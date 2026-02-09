CREATE PROCEDURE [Beta_usp_IU_SendVerificationDetailsToSDMorAM]   
-- ===============================================                          
-- Author  : Srishti Gaur                          
-- Create date : 08-Jan-2025                          
-- Description : CABID:11049        
-- =============================================    
-- Change History     
-- No  Date   Author    Desc    
-- 1  22 Apr 2025  Vaibhavi Raval  Replace SP-ATS URL -> TA-ATS URL  
-- ================================================                      
--DECLARE                    
@selectionId INT  ,                        
@IsSendMailToSDM BIT  ,                                        
@UserID INT ,                        
@IsAMValidation BIT  ,                        
@IsSDMValidation BIT  ,                        
@BillRateFromClient NUMERIC(9,2),                         
@PayRateToCandidate NUMERIC(9,2),                        
@portalID VARCHAR(255)    
AS                        
BEGIN                        
    BEGIN TRY                        
        -- Declare variables                        
		DECLARE  
			@CompanyID INT=0,
            @EmailTo VARCHAR(1000) = NULL,                          
            @EmailBCC VARCHAR(1000) = NULL,                          
            @EmailCC VARCHAR(1000) = NULL,                          
            @EmailSubject NVARCHAR(1000) = NULL,                          
            @EmailBody NVARCHAR(MAX) = NULL,                          
            @FromEmailID INT = NULL,                          
            @SenderUserID INT = NULL,                          
            @EID INT = 0,                        
            @RequirementID INT = NULL,                        
            @CandidateID INT = NULL,                        
            @ResumeID INT = NULL,                        
            @SDMName VARCHAR(255) = NULL,                        
            @CurrentUserEmail VARCHAR(255) = NULL,                        
            @Ext VARCHAR(5) = NULL,                        
            @CurrentUserName VARCHAR(255) = NULL,                        
			@PageLink VARCHAR(255) = NULL,                        
			@SourceProsUrl VARCHAR(500),                        
			@CandidateName VARCHAR(50),                  
			@OfferReceivedID INT;

		-- Fetch RequirementID and CandidateID from Selection                        
        SELECT                         
            @RequirementID = RequirementID,                        
            @CandidateID = CandidateID,                        
			@CompanyID = CompanyID                        
        FROM Selection WITH (NOLOCK)                       
        WHERE SelectionId = @selectionId;          
        
		-- Declare a table variable        
		DECLARE @RequirementUsers TABLE (        
			RecruitingManager INT,        
			AccountManager INT,        
			SDMID INT,        
			DSDID INT        
		);        
        
		-- Insert data into the table variable        
		INSERT INTO @RequirementUsers        
		SELECT RecruitingManager, AccountManager, SDMID, DSDID        
		FROM RequirementUserTxn WITH (NOLOCK)        
		WHERE RequirementID = @RequirementID;        
                
		DECLARE @EmailsTo NVARCHAR(MAX);        
        
		IF (@IsAMValidation = 1 AND @IsSDMValidation = 0)        
			BEGIN        
				SELECT @EmailsTo = STRING_AGG(ISNULL(CAST(SDMID AS NVARCHAR), ''), ',') + ',' +        
					STRING_AGG(ISNULL(CAST(DSDID AS NVARCHAR), ''), ',') + ',' +        
					STRING_AGG(ISNULL(CAST(RecruitingManager AS NVARCHAR), ''), ',')        
				FROM @RequirementUsers;        
			END        
		ELSE        
			BEGIN        
				SELECT @EmailsTo = STRING_AGG(ISNULL(CAST(AccountManager AS NVARCHAR), ''), ',') + ',' +        
					STRING_AGG(ISNULL(CAST(DSDID AS NVARCHAR), ''), ',')        
				FROM @RequirementUsers;        
			END        
        
		SET @EmailsTo = TRIM(',' FROM @EmailsTo);        
        
		SET @EmailTo  = (SELECT STUFF((        
		SELECT ', ' + UserEmail        
		FROM UserMaster WITH(NOLOCK)        
		WHERE UserID IN (SELECT Item FROM dbo.DelimitedSplit8K(@EmailsTo, ','))        
		FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, ''));        
        
                        
        -- Set SDMName by fetching DisplayUserName from UserMaster                        
        SET @SDMName = STUFF((                        
            SELECT ',' + DisplayUserName                        
            FROM UserMaster WITH (NOLOCK)                        
            WHERE UserId IN (           
                SELECT CAST(Item AS INT)                        
                FROM dbo.DelimitedSplit8K(@EmailsTo, ',')                        
                WHERE Item IS NOT NULL                        
            )                        
            FOR XML PATH(''), TYPE                        
        ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');                        
                        
        -- Set CurrentUserName and CurrentUserEmail from UserMaster                        
        SELECT                         
            @CurrentUserName = DisplayUserName,                        
            @CurrentUserEmail = UserEmail                        
        FROM UserMaster WITH (NOLOCK)                        
        WHERE UserId = @UserID AND IsActive = 1;                        
                        
        -- Set Extension from UserMaster                        
        SELECT @Ext = Extension                        
        FROM UserMaster WITH (NOLOCK)                        
        WHERE UserId = @UserID AND IsActive = 1;                        
                                                             
		-- Fetch CandidateName  from CandidateMaster                        
		SELECT @CandidateName = (ISNULL(cm.FirstName, '') + CASE                         
                WHEN ISNULL(cm.MiddleName, '') = ''                         
                THEN ''                          
                ELSE ' ' + ISNULL(cm.MiddleName, '')                          
                END +  ' '                         
        + ISNULL(cm.LastName, ''))                        
        FROM CandidateMaster cm WITH (NOLOCK)                        
        WHERE CandidateID = @CandidateID ;                        
                        
		-- Set EmailSubject based on IsSendMailToSDM flag                        
        SET @EmailSubject = CASE                         
            WHEN @IsSendMailToSDM = 1 THEN 'Action Required: Validation of Pay Rate, Bill Rate, and Candidate Source'                        
            ELSE ISNULL(@CandidateName, '')  + ' bill rate, pay rate and source portal Validation is received.'                        
        END;                        
                        
		-- Set PageLink dynamically                    
		BEGIN        
			--SELECT @RangamCareerSiteUrl = KeyValue FROM AppConfig WITH (NOLOCK) WHERE CompanyID = 1 AND KeyText = 'SiteURL';                                                    
			--SET @RangamCareerSiteUrl = RTRIM(@RangamCareerSiteUrl);         
		   SELECT @SourceProsUrl =  RTRIM(KeyValue)      
			 FROM AppConfig      
			WHERE CompanyID = 1 AND KeyText = 'TalentArbor.SiteURL'  
		END        
                      
                        
		SET @OfferReceivedID = (
			SELECT TOP 1 OfferReceivedID
			FROM OfferReceivedtxn WITH(NOLOCK)
			WHERE MultipleselectionID IN (
				SELECT MultipleSelectionID
				FROM Multipleselection WITH(NOLOCK)
				WHERE selectionid = @SelectionID AND actiontaken = 6
			)
			ORDER BY OfferReceivedID DESC -- or any logic to pick the correct one
		);                
                  
		-- Construct the PageLink with proper handling of null values          
        
		SET @PageLink = @SourceProsUrl + 'TalentManagement/Stages/OfferReceived'+                      
                '?selid=' + CAST(ISNULL(@selectionId, 0) AS VARCHAR) +                        
                '&cid=' + CAST(ISNULL(@CandidateID, 0) AS VARCHAR) +              
                '&rid=' + CAST(ISNULL(@RequirementID, 0) AS VARCHAR) +                        
                '&aid=6' +                        
                '&isAMValidation=true';           
          
                        
        -- Prepare EmailBody                       
		SET @EmailBody = CASE WHEN @IsAMValidation = 1 AND @IsSDMValidation = 0 THEN                         
			(SELECT TOP 1 ViewContent FROM ViewMaster WITH (NOLOCK) WHERE CompanyID=@CompanyID AND ViewName = 'SDMorRecruitmentmanagerapproval')                        
		ELSE                         
			(SELECT TOP 1 ViewContent FROM ViewMaster WITH (NOLOCK) WHERE CompanyID=@CompanyID AND ViewName = 'AMorRecruitmentmanagerapproval')                        
		END;                        
        
		SET @EmailBody = CASE WHEN @IsAMValidation = 1 AND @IsSDMValidation = 0                         
			THEN REPLACE(@EmailBody, '#SDMName#', @SDMName)                        
		ELSE                         
			REPLACE(@EmailBody, '#AMName#', @SDMName)                        
		END;                      
                        
		SET @EmailBody = REPLACE(@EmailBody, '#candidateName#', @CandidateName)                        
		SET @EmailBody = REPLACE(@EmailBody, '#PageLink#', @PageLink);                        
        SET @EmailBody = REPLACE(@EmailBody, '#ExtNo#', 'Ext:' + ISNULL(@Ext, '--'));                        
        SET @EmailBody = REPLACE(@EmailBody, '#UserEmail#', ISNULL(@CurrentUserEmail, '--'));                        
        SET @EmailBody = REPLACE(@EmailBody, '#UserName#', ISNULL(@CurrentUserName, '--'));                       
                      
                      
                        
		EXEC [dbo].[Beta_usp_IU_EmailToCandidate]                          
			@FromEmailID = 1,                          
			@EmailTo = @EmailTo,                          
			@EmailSubject = @EmailSubject,                          
			@EmailBody = @EmailBody,                          
			@EmailSentTypeID = 1,                          
			@CandidateID = @CandidateID,                          
			@RequirementID = @RequirementID,                          
            @UserID = @UserID,                          
            @CompanyID = @CompanyID;                        
                        
                        
		SET @EID = (Select TOP 1 EmailtoCandidateID From EmailToCandidate WITH(NOLOCK) ORDER BY EmailtoCandidateID DESC);                              
                    
	   IF @CandidateID IS NOT NULL                               
		   BEGIN                                                      
			   UPDATE CandidatePortal                                       
			   SET PortalNameID = @PortalID                                       
			   WHERE CandidateID= @CandidateID;                               
		   END;                  
                   
	   IF @OfferReceivedID <> 0                              
		   BEGIN                                                      
			   UPDATE OfferReceivedInformation                                       
			   SET BillRateFromClient = @BillRateFromClient                                       
			   WHERE PayRateToCandidate= @PayRateToCandidate;                               
		   END;                   
                    
        -- Insert email notification details into history                        
        INSERT INTO UserEmailNotificationHistorytxn                        
            (SelectionId, ActionDateTime, EmailNotificationToUserId, SenderID, ReceiverEmail , IsAMValidation , IsSDMValidation,SenderName , DisplayReceiverName, BillRateFromClient , PayRateToCandidate , PortalNameID)                        
        VALUES                        
            (@selectionId, GETDATE(), @EID, @UserID, @EmailTo , @IsAMValidation , @IsSDMValidation, @CurrentUserEmail , @SDMName , @BillRateFromClient , @PayRateToCandidate , @portalID);                        
                          
		select @EID;                        
                        
    END TRY                        
    BEGIN CATCH                        
        -- Error handling procedure                        
        EXEC uspErrorHandling;                        
    END CATCH                        
END;

GO

