  
CREATE PROCEDURE [dbo].[Beta_usp_Assessment_Marketing_Note]    
/*          
 Author  : Haresh          
 Updated On : 11/10/2018          
 Description : Requirement Wise Candidate Assessment Details...           
 Parameters : Exec [Beta_usp_Assessment_Marketing_Note] 128607,'',225,1,1    
*/          
--Update History :-          
--===================================================          
--SrNo.     UpdatedDate     UpdatedBy  Description          
--1.        24 Nov 2024     Kruti tur  Added DelimitedSplit8K(@RequirementID, ',')       
--2.  9 July 2024  Srishti Gaur    Added Else condition for subject line - CABID:10625      
--3   11/09/2024  Haresh Kyada AND Client.ClientAccountTypeID=@AccountType  remove this for swith account not used any more in Sourcpros now working based on compnayID jobs    
--4   24/04/2025  Jaimin Patel    remove hypen in subject line as per lava singh concern  
--===================================================          
(          
    @RequirementID VARCHAR(1000)  = 0          
    ,@CandidateIDs VARCHAR(1000) = NULL          
    ,@UserID INT=0          
    ,@AccountType INT=1          
    ,@CompanyID TINYINT=1            
)          
AS          
BEGIN          
 BEGIN TRY          
  SET NOCOUNT ON          
  CREATE TABLE #tblReturn (          
   rowId INT IDENTITY(1,1)          
   ,CandidateID INT          
   ,EndDate DATETIME NULL          
   ,IsInCooling BIT NULL          
   )          
            
  DECLARE @minReq INT          
  DECLARE @maxReq INT          
            
  DECLARE @CandidateID INT=0          
  DECLARE @SelectionID INT          
  Declare @ClientCoolingOffPeriod INT          
  Declare @EndDate DATETIME          
  Declare @ClientID INT          
          
  DECLARE @tblCandidate TABLE(rowId INT,CandidateID INT)          
          
  INSERT INTO @tblCandidate          
  SELECT * FROM DelimitedSplit8K(@CandidateIDs, ';')          
          
  --DELETE UNSUBSCRIBE AND BLACKLISTED CANDIDATE  AND NOT HIRABLE FOR CLIENT          
          
  DELETE FROM @tblCandidate WHERE CandidateID IN(              
    SELECT CNR.CandidateID from CandidateNotRehireable CNR WITH (NOLOCK)           
     INNER JOIN CandidateNotRehireableTxn CNRT WITH (NOLOCK)           
      ON CNR.CandidateNotRehireableID=CNRT.CandidateNotRehireableID          
     INNER JOIN RequirementMaster RM WITH (NOLOCK)           
      ON RM.ClientID = CNRT.ClientID          
     INNER JOIN @tblCandidate TC          
      ON TC.CandidateID=CNR.CandidateID          
    WHERE RequirementID in (SELECT Item FROM DelimitedSplit8K(@RequirementID, ','))          
     AND RM.CompanyID=@CompanyID           
   )          
            
  --GET REQUIREMENT'S CLIENT AND ITS COOLING PERIOD.          
  SELECT @ClientCoolingOffPeriod=cm.CoolingOffPeriod,@Clientid=cm.ClientID           
  FROM RequirementMaster rm  WITH (NOLOCK)           
   INNER JOIN ClientMaster cm  WITH (NOLOCK)            
    ON rm.ClientID=cm.ClientID           
  WHERE rm.RequirementID in (SELECT Item FROM DelimitedSplit8K(@RequirementID, ','))           
   AND cm.CoolingOffPeriod IS NOT NULL          
   AND RM.CompanyID=@CompanyID           
  --GET CANDIDATE AND INSERT IN SELECTION          
  --=====================CHECK HIRED ON COOLING PERIOD==========================================          
  INSERT INTO #tblReturn           
  SELECT TC.CandidateID,          
   (SELECT top 1 MAX(EE.EmploymentExpectedEndDate)          
    FROM EmploymentEnd ee WITH (NOLOCK)          
     INNER JOIN EmploymentOfferAcceptedTXN eot WITH (NOLOCK)          
      ON ee.EmploymentOATXNID = eot.EmploymentOATXNID          
     INNER JOIN OfferAcceptedTXN otxn WITH (NOLOCK)          
      ON otxn.OfferAcceptedTXNID = eot.OfferAcceptedTXNID          
     INNER JOIN MultipleSelection ms WITH (NOLOCK)          
      ON ms.MultipleSelectionID = otxn.MultipleSelectionID          
     INNER JOIN Selection s WITH (NOLOCK)            
      ON s.SelectionID = ms.SelectionID          
     INNER JOIN RequirementMaster rm WITH (NOLOCK)          
      ON rm.RequirementID = s.RequirementID          
    WHERE CandidateID = TC.CandidateID           
     AND rm.ClientID =@ClientID          
     AND RM.CompanyID=@CompanyID           
    GROUP BY EE.EmploymentOATXNID,EE.ModifiedDate          
    having ee.ModifiedDate = (Select max(ModifiedDate) from EmploymentEnd ee1 WITH (NOLOCK) where ee1.EmploymentOATXNID = ee.EmploymentOATXNID))          
  ,0           
  FROM @tblCandidate TC            
          
  UPDATE #tblReturn SET EndDate=DATEADD(MONTH,ISNULL(@ClientCoolingOffPeriod,0),EndDate)          
  ,IsInCooling=CASE WHEN DATEADD(MONTH,ISNULL(@ClientCoolingOffPeriod,0),EndDate)<=GETDATE()           
   THEN 1 ELSE 0 END          
          
  DELETE FROM #tblReturn WHERE IsInCooling=1          
          
  --===============================================================          
  --CHECK IF USER ROLE ID SEARCH ASSOCIATE THEN DEFAULT SIGNATURE IS RC OF REQUIREMENT          
  DECLARE @RoleID INT           
  DECLARE @FromEmailID INT           
            
  SELECT @RoleID=RoleID FROM UserMaster WITH(NOLOCK)          
   WHERE UserID=@UserID          
  ---================IF USER ROLE IS SA,AM,OR AUTO GENERATE USER THEN SELECT DEFAULT RECRUITER========          
  --added Junior SA ,Senior SA, SA Tema Lead          
  IF (@CompanyID=1 AND(@RoleID IN(10,37,31,32) OR  @UserID=55 or @RoleID = 2))          
   BEGIN          
    SELECT @UserID = MAX(RAS.UserID)          
    FROM RequirementAssignTxn RAS WITH(NOLOCK)           
     INNER JOIN UserMaster UM WITH(NOLOCK)           
      ON UM.UserID=RAS.UserID          
    WHERE UM.IsActive=1           
     AND RAS.IsRequirementAssignedActive=1           
     AND RAS.RequirementID in (SELECT Item FROM DelimitedSplit8K(@RequirementID, ','))          
   END          
  ---==========================================================          
            
  --check from email ID of USER if Null then set default Email Account for Sending mail          
  SELECT @FromEmailID=fem.FromEmailID           
  FROM UserMaster UM WITH (NOLOCK)           
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON uct.UserID=um.UserID and uct.ClientAccountTypeID=@AccountType          
   LEFT JOIN FromEmailMaster FEM WITH (NOLOCK)          
     ON FEM.ClientAccountTypeID=@AccountType          
      AND uct.FromEmailID=fem.FromEmailID          
   WHERE UM.UserID= @UserID          
            
  IF(@CompanyID=1 AND @FromEmailID is null)          
   BEGIN          
    SET @FromEmailID=          
     CASE WHEN @AccountType=1 THEN           
      1           
     ELSE           
      CASE WHEN  @AccountType=2 THEN           
        17          
      ELSE          
       1          
      END          
     END              
   END          
  ---==========================================================          
            
  ---==========================================================          
  --check candidate is mareketing mail send or not          
  ---==========================================================          
  DECLARE @RemainingSendEmail VARCHAR(4000)          
  DECLARE @SendEmail VARCHAR(4000)          
  DECLARE @RemainingCandidateIDs VARCHAR(4000)          
  DECLARE @SendCandidateIDs VARCHAR(4000)          
             
  DECLARE @SendIDs VARCHAR(4000)          
  DECLARE @RemainingIDs VARCHAR(4000)          
            
  DECLARE @tblRemainingCandidate TABLE(CandidateID INT,Email VARCHAR(255))          
            
  INSERT INTO @tblRemainingCandidate          
  SELECT DISTINCT CM.CandidateID,cm.Email--,ETC.EmailToCandidateID ,ETC.EmailSentTypeID,ETC.RequirementID          
   FROM CandidateMaster CM WITH(NOLOCK)          
    INNER JOIN #tblReturn tt on tt.CandidateID=CM.CandidateID          
    LEFT OUTER JOIN EmailToCandidateTxn ECT WITH(NOLOCK)          
     ON ECT.CandidateID=CM.CandidateID           
    LEFT OUTER JOIN EmailToCandidate ETC WITH(NOLOCK)          
     ON ETC.EmailToCandidateID =  ECT.EmailToCandidateID    
    WHERE ECT.CandidateID = tt.CandidateID           
     AND ETC.RequirementID in (SELECT Item FROM DelimitedSplit8K(@RequirementID, ','))          
     AND ETC.CompanyID=@CompanyID          
     AND ETC.EmailSentTypeID=2          
     AND cm.Email IS NOT NULL          
          
            
  SELECT @SendEmail=STUFF((          
      SELECT ';' + Email           
      FROM @tblRemainingCandidate          
      FOR XML PATH('')), 1, 1, '')          
  SELECT @SendCandidateIDs=STUFF((          
      SELECT ';' + CONVERT(VARCHAR,CandidateID )          
      FROM @tblRemainingCandidate          
      FOR XML PATH('')), 1, 1, '')          
          
  SELECT @RemainingSendEmail=STUFF((          
      SELECT DISTINCT ';' + cm.Email           
      FROM CandidateMaster CM WITH(NOLOCK)          
      INNER JOIN #tblReturn tt           
       ON tt.CandidateID=CM.CandidateID          
      LEFT OUTER JOIN  @tblRemainingCandidate trc           
       ON trc.CandidateID=tt.CandidateID          
      WHERE trc.CandidateID IS NULL          
      AND cm.Email IS NOT NULL          
      FOR XML PATH('')), 1, 1, '')          
            
  SELECT @RemainingCandidateIDs=STUFF((          
      SELECT DISTINCT ';' + CONVERT(VARCHAR,cm.CandidateID )          
      FROM CandidateMaster CM WITH(NOLOCK)          
      INNER JOIN #tblReturn tt ON tt.CandidateID=CM.CandidateID          
      LEFT OUTER JOIN  @tblRemainingCandidate trc           
 ON trc.CandidateID=tt.CandidateID          
      WHERE trc.CandidateID IS NULL           
       AND cm.Email IS NOT NULL          
      FOR XML PATH('')), 1, 1, '')          
          
            
  --==SET Signature          
  DECLARE @RequirementMarketingNoteText VARCHAR(MAX)          
  SELECT @RequirementMarketingNoteText=RequirementMarketingNoteText          
  FROM RequirementMarketingNote RM WITH(NOLOCK) WHERE           
   RM.RequirementID in (SELECT Item FROM DelimitedSplit8K(@RequirementID, ','))           
            
  DECLARE @UName VARCHAR(50),@UEmail VARCHAR(255),@UExt VARCHAR(5),@UWorkPhone VARCHAR(15)          
  SELECT @UName=DisplayUserName,@UExt=Extension,@UWorkPhone=WorkPhone          
  FROM UserMaster UM WITH(NOLOCK)          
   WHERE um.UserID=@UserID          
  select @UEmail=Email from FromEmailMaster WITH(NOLOCK) WHERE FromEmailID=@FromEmailID          
  SET @RequirementMarketingNoteText= REPLACE(REPLACE          
   (REPLACE          
    (REPLACE(@RequirementMarketingNoteText,'#UserName#',isnull(@UName,''))          
     ,'#UserEmail#',isnull(@UEmail,''))          
        ,'#UserDirectPhone#',CASE WHEN @UWorkPhone IS NOT NULL AND @UWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UWorkPhone ELSE '' END)          
      ,'#ExtNo#',isnull(@UExt,''))          
  --end of set signature          
          
  SELECT RM.RequirementID          
   ,RM.RequirementCode          
    ,SubjectLine =RM.SubjectLine
   ,JTM.JobTitleText          
   ,rm.RequirementDuration          
   ,rm.RequirementJobDescription          
   ,RequirementMarketingNoteText=@RequirementMarketingNoteText          
   ,AD.BaseAddress          
   ,DisplayUserName = UM.DisplayUserName           
   ,DisplaySMTPName = CASE WHEN FEM.ClientAccountTypeID = 2 THEN 'SourcePros' ELSE UM.DisplayUserName END           
   ,UM.Extension          
   ,Roles.RoleName          
   ,@RemainingSendEmail AS RemainingSendEmail          
   ,@RemainingCandidateIDs AS  RemainingCandidateIDs          
   ,@SendEmail AS  SendEmail          
   ,@SendCandidateIDs AS  SendCandidateIDs          
   ,CMS.ServerName          
   ,CMS.Port          
   ,CMS.IsSSLRequired          
   ,CMS.IsActive as ServerActive          
   ,CMS.IsSMTPOrPOP3          
   ,fem.FromEmailID          
   ,fem.UserName          
   ,fem.Email AS  UserEmail          
   ,fem.[Password]          
   ,fem.IsActive AS  UserEmailActive          
   ,um.UserID          
   FROM RequirementMaster rm  WITH (NOLOCK)     
    INNER JOIN ClientMaster Client WITH (NOLOCK)          
     ON  Client  .ClientID=RM.ClientID           
    LEFT OUTER JOIN RequirementMarketingNote RMN  WITH (NOLOCK)          
     ON  RMN.RequirementID=rm.RequirementID          
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK)          
     ON  JTM.JobTitleID=rm.JobTitleID          
    LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)          
     ON  RL.RequirementID=RM.RequirementID          
    LEFT JOIN Beta_vw_AddressDetail AD           
     ON AD.AddressID=RL.AddressID          
    LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)           
     ON  UM.UserID= @UserID          
    LEFT OUTER JOIN RoleMaster Roles WITH (NOLOCK)          
     ON  Roles.RoleID=UM.RoleID          
    LEFT OUTER JOIN FromEmailMaster FEM WITH (NOLOCK)          
     ON  fem.FromEmailID=@FromEmailID          
      AND FEM.ClientAccountTypeID=@AccountType          
    LEFT OUTER JOIN CompanyServerMaster CMS WITH (NOLOCK)          
     ON CMS.CompanyServerID=fem.CompanyServerID          
   WHERE  RM.RequirementID in (SELECT Item FROM DelimitedSplit8K(@RequirementID, ','))          
    --AND Client.ClientAccountTypeID=@AccountType          
   DROP TABLE #tblReturn          
 END TRY          
          
 BEGIN CATCH          
  EXEC uspErrorHandling          
 END CATCH;          
END

GO

