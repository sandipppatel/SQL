  
  
CREATE PROCEDURE [dbo].[Beta_usp_Shortlisted_EmailDetail_ToCandidate]  
-- =============================================  
-- Author:  Drashti Patel   
-- Create date: 24th Dec 2018  
-- Description: Get shortlisted email details for candidate email  
-- Updated On : 3/2/2022  
--Added Recruiters Email for CCTo (Request from Bhavin)  
  
--EXEC Beta_usp_Shortlisted_EmailDetail_ToCandidate 12464,27645343,1,1  
-- =============================================  
--Update History :-  
------------------------------------------------------------------------------------------------------  
--SrNo.       UpdatedDate        UpdatedBy          Description  
--1          16-July-2024       Shailesh Desai    CAB ID 10530  
--2          13-Sep-2024       Brijesh		    CAB ID 10768  
-- Add the parameters for the stored procedure here  
@UserID              INT     = 0,  
@SelectionID         INT     = 0,  
@CompanyID           TINYINT = 0,  
@ClientAccountTypeID INT     = 0  
AS  
     BEGIN  
        BEGIN TRY  
            SET NOCOUNT ON;  
  
            --Email body  
            DECLARE @EmailBody VARCHAR(MAX)= NULL;  
            IF(@ClientAccountTypeID = 2)  
            BEGIN  
                SELECT @EmailBody = ViewContent  
                FROM ViewMaster WITH (NOLOCK)  
                WHERE ViewPath = '/Views/MailTemplate/talonShortlistedEmail.cshtml'  
                AND CompanyID = @CompanyID;  
            END;  
            ELSE  
            BEGIN  
                SELECT @EmailBody = ViewContent  
                FROM ViewMaster WITH (NOLOCK)  
                WHERE ViewPath = '/Views/MailTemplate/ShortlistedEmail.cshtml'  
                AND CompanyID = @CompanyID;  
            END;  
  
            -- User Detail   
            DECLARE @FromEmailID INT= 0;  
            DECLARE @Ext VARCHAR(5)= NULL;  
            DECLARE @CurrentUserEmail VARCHAR(255)= NULL;  
            DECLARE @CurrentUserName VARCHAR(50)= '';  
            DECLARE @LoginUserEmail VARCHAR(50)= '';  
            DECLARE @UserCellNo VARCHAR(20)= '';  
            DECLARE @UserWorkPhone VARCHAR(20)= '';  
  
  
   -- SELECT @Ext=Extension  
   -- ,@FromEmailID=FM.FromEmailID  
   -- ,@CurrentUserEmail=FM.Email  
   -- ,@CurrentUserName=UM.DisplayUserName   
   -- ,@LoginUserEmail=um.UserEmail  
   --FROM UserMaster UM WITH(NOLOCK)  
   -- INNER JOIN UserCompanyTxn uct WITH(NOLOCK)  
   --  ON uct.UserID=um.UserID   
   -- INNER JOIN FromEmailMaster FM WITH(NOLOCK)  
   --  ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1      
   --WHERE UM.UserID=@UserID   
   -- AND uct.ClientAccountTypeID=@ClientAccountTypeID   
   -- AND uct.CompanyID=@CompanyID  
  
  
            IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL  
            BEGIN  
                DROP TABLE #UserTemp;  
            END;  
  
            CREATE TABLE #UserTemp  
            (  
     
            Extension VARCHAR(5),  
            FromEmailID INT,  
            CurrentUserEmail VARCHAR(255),  
            CurrentUserName VARCHAR(50),  
            LoginUserEmail VARCHAR(50),  
            UserCellNo VARCHAR(20),  
            UserWorkPhone VARCHAR(20),  
            )  
  
            INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID, @CompanyID, @ClientAccountTypeID   
  
            SELECT   
            @Ext=Extension  
            ,@FromEmailID=FromEmailID  
            ,@CurrentUserEmail=CurrentUserEmail  
            ,@CurrentUserName=CurrentUserName   
            ,@LoginUserEmail=LoginUserEmail  
            ,@UserCellNo=UserCellNo  
            ,@UserWorkPhone=UserWorkPhone  
            FROM #UserTemp  
  
  
            -- Requirement and Candidate Details   
            DECLARE @CandidateName VARCHAR(150)= NULL;  
            DECLARE @RequirementCode VARCHAR(50)= NULL;  
            DECLARE @RequirementJobTitle VARCHAR(150)= NULL;  
            DECLARE @RequirementAddress VARCHAR(150)= NULL;  
            DECLARE @RequirementClient VARCHAR(250)= NULL;  
            DECLARE @RequirementID INT= 0;  
            DECLARE @CandidateID INT= 0;  
            DECLARE @CandidateFName VARCHAR(100)= NULL;  
            DECLARE @EmailTo VARCHAR(1000)= NULL;  
            DECLARE @RecruiterEmail Varchar(MAX)=NULL  
            DECLARE @AMEmail Varchar(MAX)=NULL  
            DECLARE @TLMEmail Varchar(MAX)=NULL  
            DECLARE @SDMEmail Varchar(MAX)=NULL  
            DECLARE @EmailCC Varchar(MAX)=NULL  
            DECLARE @DSDEmail Varchar(MAX)=NULL  
            DECLARE @DFEmail Varchar(MAX)=NULL
            DECLARE @ContactUsLink VARCHAR(250)= NULL; 

            SELECT @ContactUsLink = KeyValue 
            FROM AppConfig WITH(NOLOCK)  
            WHERE KeyText='CM.ContactUsPageLink'
  
            SELECT @CandidateID = s.CandidateID,  
                @RequirementID = RM.RequirementID,  
                --@CandidateName = NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''),  
                @CandidateName = ISNULL(FirstName,NULLIF(LastName, '')),  
                @CandidateFName = FirstName,  
                @RequirementCode = ISNULL(rm.RequirementCode, '--'),  
                @RequirementJobTitle = ISNULL(jtlm.JobTitleText, '--'),  
                @RequirementAddress = CASE  
                                            WHEN RM.IsRemoteLocation = 1  
                                            THEN 'Remote'  
                                            ELSE am.BaseAddress  
                                        END,  
                @RequirementClient = CLM.ClientName,  
                @EmailTo = CM.Email,  
                @AMEmail=AccountManager.UserEmail,  
                @TLMEmail=TeamLead.UserEmail,  
                @SDMEmail=SDM.UserEmail,  
                @DSDEmail=DSD.UserEmail,  
                @DFEmail=DF.UserEmail  
            FROM Selection S  
            INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
            INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
            INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID  
            LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID  
            LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON am.AddressID = rl.AddressID  
            LEFT OUTER JOIN JobTitleMaster jtlm WITH (NOLOCK) ON jtlm.JobTitleID = rm.JobTitleID  
            LEFT OUTER JOIN RequirementUserTxn RMUSER WITH(NOLOCK) ON RMUSER.RequirementID=rm.RequirementID  
            LEFT OUTER JOIN UserMaster TeamLead WITH(NOLOCK) ON RMUSER.TeamLead=TeamLead.UserID  
            LEFT OUTER JOIN UserMaster AccountManager WITH(NOLOCK) ON RMUSER.AccountManager=AccountManager.UserID  
            LEFT OUTER JOIN UserMaster SDM WITH(NOLOCK) ON RMUSER.SDMID=SDM.UserID  
            LEFT OUTER JOIN UserMaster DSD WITH(NOLOCK) ON RMUSER.DSDID=DSD.UserID  
            LEFT OUTER JOIN UserMaster DF WITH(NOLOCK) ON RMUSER.DirectorFulfillmentID=DF.UserID  
            WHERE s.SelectionID = @SelectionID  
            AND S.CompanyID = @CompanyID;              
         
            --Added By sweta Bhavin's request  
            SET @RecruiterEmail =STUFF(  
                                (  
                                    SELECT+';'+UM.UserEmail  
                                    FROM Selection S WITH(NOLOCK)   
            INNER JOIN CandidateMaster CM WITH(NOLOCK)  
            ON CM.CandidateID=S.CandidateID  
            INNER JOIN MultipleSelection MS WITH(NOLOCK)  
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
            --Replace above values in Email Body  
            DECLARE @EmailSubject VARCHAR(1000)= NULL;  
            IF(@EmailBody IS NOT NULL)  
            BEGIN  
                SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(RTRIM(LTRIM(@CandidateName)), '--'));  
                SET @EmailBody = REPLACE(@EmailBody, '#JobCode#', ISNULL(@RequirementCode, '--'));  
                SET @EmailBody = REPLACE(@EmailBody, '#JobTitle#', ISNULL(@RequirementJobTitle, '--'));  
                SET @EmailBody = REPLACE(@EmailBody, '#JobLocation#', ISNULL(@RequirementAddress, '--'));  
                SET @EmailBody = REPLACE(@EmailBody, '#ClientName#', ISNULL(@RequirementClient, '--'));  
                SET @EmailBody = REPLACE(@EmailBody, '#ExtNo#', 'Ext:'+ISNULL(@Ext, '-'));  
                SET @EmailBody = REPLACE(@EmailBody, '#UserEmail#', ISNULL(@CurrentUserEmail, '--'));  
                SET @EmailBody = REPLACE(@EmailBody, '#UserName#', ISNULL(@CurrentUserName, '--'));  
                --SET @EmailBody = REPLACE(@EmailBody, '#UserWorkPhone#', ISNULL(@UserWorkPhone, '--'));  
                SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)  
                --SET @EmailSubject = 'Resume Shortlisted at '+ISNULL(@RequirementClient, '--')+' for '+ISNULL(@RequirementCode, '--')+' [Job Seeker: '+ISNULL(@CandidateFName, '--')+']';  
                SET @EmailSubject = 'Progress Update - Your Application for '+ISNULL(@RequirementJobTitle, '--')+' Role';  
                --SET @EmailCC= REPLACE(ISNULL(@SDMEmail,'')+';'+ISNULL(@TLMEmail,'')+';'+ISNULL(@AMEmail+';','')+ISNULL(@RecruiterEmail,'')+';'+ISNULL(@DSDEmail,'')+';'+ISNULL(@DFEmail,''),';;',';')   --Added By sweta Bhavin's request  
                SET @EmailBody = REPLACE(@EmailBody, '#ContactUsLink#', ISNULL(@ContactUsLink, '--')); 

				SET @EmailCC = dbo.Beta_Udf_NormalizeEmailString(CONCAT(
			    ISNULL(@SDMEmail, ''), ';',
			    ISNULL(@TLMEmail, ''), ';',
			    ISNULL(@AMEmail, ''), ';',
			    ISNULL(@RecruiterEmail, ''), ';',
			    ISNULL(@DSDEmail, ''), ';',
			    ISNULL(@DFEmail, '')
			));

	
	END;   
  
             SELECT @RequirementID AS RequirementID,  
                    @CandidateID AS CandidateID,  
                    @EmailTo AS EmailTo,  
                    @EmailBody AS EmailBody,  
                    @EmailSubject AS EmailSubject,  
     @EmailCC as CCTo;  
  
  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

