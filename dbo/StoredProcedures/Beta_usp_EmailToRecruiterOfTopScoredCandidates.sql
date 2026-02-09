



CREATE PROCEDURE [Beta_usp_EmailToRecruiterOfTopScoredCandidates]
--=================================================================
        --Author        :    Kruti Tur
        --Created ON.    :    22/05/2023
        --Parameter        :    exec [Beta_usp_EmailToRecruiterOfTopScoredCandidates] @CompanyID=1,@RequirementID = 46030,@TemplateID = 125, @RecruiterID  = 12
--=================================================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)        Sunil Jadhav     25 May 2023           CABID 9426             Restructred the SP for EmailToRecruiter containing more than 2 candidate names 
--=================================================================
--DECLARE
 @CompanyID TINYINT=0
,@RequirementID INT = 0
,@TemplateID INT = 125
,@RecruiterID int = 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON

 

  IF OBJECT_ID('tempdb..#temp_topCandidate') IS NOT NULL
    BEGIN
      DROP TABLE #temp_topCandidate        
    END

        CREATE TABLE #temp_topCandidate 
                                       (
                                        ID INT Identity (1,1),
                                        CandidateID INT,
                                        CandidateName NVARCHAR(500),
                                        Email VARCHAR (255)
                                        )

INSERT INTO #temp_topCandidate (CandidateID,CandidateName,Email)
     SELECT TOP 10 trsm.CandidateID,CONCAT(UPPER(LEFT(cm.FirstName,1))+LOWER(SUBSTRING(cm.FirstName,2,LEN(cm.FirstName))),' ',UPPER(LEFT(cm.LastName,1))+LOWER(SUBSTRING(cm.LastName,2,LEN(cm.LastName)))) as CandidateName,Cm.Email
           FROM tempresumematch trsm 
           INNER JOIN CandidateMaster cm ON cm.CandidateID = trsm.CandidateID
            WHERE Score >= 50 and RequirementID = @RequirementID 
            ORDER BY Score DESC

 

    DECLARE @RecruitersName NVARCHAR(50);
    DECLARE @JobPosition NVARCHAR(50);
    DECLARE @ClientName NVARCHAR(50);
    DECLARE @JobTitleID int;
    DECLARE @EmailBody VARCHAR(MAX)=NULL
    DECLARE @EmailSubject VARCHAR(500) = NULL
    DECLARE @EmailTo VARCHAR(255) = NULL
	DECLARE @JobCode VARCHAR(255) = NULL

SELECT TOP 1 @RecruitersName = DisplayUserName, @EmailTo = UserEmail  from UserMaster where UserID = @RecruiterID

 
SELECT @JobTitleID = rm.JobTitleID  ,
       @JobPosition = jtm.JobTitleText ,
	   @ClientName = cm.ClientName ,
	   @JobCode = rm.RequirementCode
	  from RequirementMaster rm WITH (NOLOCK)
      INNER JOIN JobTitleMaster jtm WITH (NOLOCK) on jtm.JobTitleID  = rm.JobTitleID 
      INNER JOIN ClientMaster cm WITH (NOLOCK) on cm.ClientID = rm.ClientID
      WHERE rm.RequirementID = @RequirementID 
	  SET @EmailSubject = CONCAT(@JobCode , ' - The Top candidates who perfectly align with Artie''s Job Requirement.')
 
IF (SELECT COUNT(1) from #temp_topCandidate ) > 0
BEGIN 

DECLARE @url VARCHAR(1000)=NULL
DECLARE @SourceProsUrl VARCHAR(500)= NULL;             

   SELECT @SourceProsUrl=KeyValue FROM AppConfig WHERE KeyText='SiteURL.Old' AND CompanyID = @CompanyID


  DECLARE @HTML NVARCHAR (4000)     
  DECLARE @tableHTML nvarchar(max)
            DECLARE @Table NVARCHAR(MAX) = '' 

            IF (SELECT COUNT(1) FROM #temp_topCandidate) > 0
                BEGIN
                    SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
                        '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a target="_blank" href="'+ @SourceProsUrl+'en-us/Front/Candidate/Details/'+LTRIM(RTRIM(STR(CandidateID)))+ '">'+ CandidateName+
 '</a></td>' +
                        '</tr>'
                    FROM #temp_topCandidate

                    SET @tableHTML =
                        N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
                        N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
                        <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Candidates Name</th>
                         </tr>' + @Table +    N'</table>'

                    --SELECT @tableHTML as html
             SET @HTML =@tableHTML
                END
 

SELECT TOP  1 @EmailBody=  TemplateFile from TemplateMaster where TemplateID=125

DECLARE @requirementIDText varchar(255) = cast(@RequirementID as varchar(255))

SET @EmailBody=REPLACE(@EmailBody,'#JobPositionUrl#', ISNULL((@SourceProsUrl+'en-us/Front/Assessment/TempResumeMatch/'+ @requirementIDText),''));
SET @EmailBody=REPLACE(@EmailBody,'#JobPosition#', ISNULL(@JobPosition,''));
SET @EmailBody=REPLACE(@EmailBody,'#RecruiterName#', ISNULL(@RecruitersName,''));
SET @EmailBody=REPLACE(@EmailBody,'#ClientNameURL#', ISNULL(@SourceProsUrl+'en-us/Front/Client/Details/'+@ClientName,''));
SET @EmailBody=REPLACE(@EmailBody,'#ClientName#', ISNULL(@ClientName,''));
SET @EmailBody=REPLACE(@EmailBody,'#CandidateTable#', ISNULL(@HTML,''));



        DECLARE @FromEmailID INT=0
        DECLARE @EmailText VARCHAR(255)=@EmailBody
        DECLARE @CurrentUserEmail VARCHAR(255)=NULL
        DECLARE @CurrentUserName VARCHAR(50)=''
        DECLARE @UserID INT =@RecruiterID
        DECLARE @ID INT=0
		DECLARE @EmailToCC varchar(255) = NULL
 

        SELECT 
            @FromEmailID=FM.FromEmailID,
            @CurrentUserEmail=FM.Email,
            @CurrentUserName=UM.DisplayUserName 
        FROM UserMaster UM WITH(NOLOCK)
        INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
            ON uct.UserID=um.UserID 
        INNER JOIN FromEmailMaster FM WITH(NOLOCK)
            ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1                    
        WHERE UM.UserID=@UserID 
            AND UCT.CompanyID=@CompanyID

		SELECT  @EmailToCC = UserEmail   FROM UserMaster UM WITH(NOLOCK) 
		inner join RequirementUserTxn rut on rut.TeamLead = UM.UserID where RequirementID = @RequirementID

            EXEC Beta_usp_IU_EmailNotificationToUser
                                @EmailTo,
                                NULL,
                                @EmailToCC,
                                @EmailSubject,
                                @EmailBody,
                                @FromEmailID,
                                @UserID,
                                @CompanyID,                                
                                @ID OUTPUT    

                    SELECT @ID;    
 
   DROP TABLE #temp_topCandidate
END 
   ELSE 
       BEGIN
           SELECT  'No Matching Candidate Exist' 
       END 
  END TRY

    BEGIN CATCH
        EXEC uspErrorHandling
    END CATCH;
END

GO

