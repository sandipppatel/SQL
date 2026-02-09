CREATE PROCEDURE [Beta_usp_Get_Hiring_Notification_ToCandidate]  
--Author  : Haresh Kyada  
--Updated On : 02/20/2019  
--Description : Hiring email notification to candidate...   
--Parameters : Exec [Beta_usp_Get_Hiring_Notification_ToCandidate]  10948876,1081,1  
(  
@SelectionID INT = NULL  
,@UserID INT=0  
,@ClientAccountTypeID INT=NULL  
,@CompanyID TINYINT = NULL  
)  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
  DECLARE @ParentCompanyID int=1
  select @ParentCompanyID=keyvalue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.ParentCompany' 

  
  DECLARE @EmailBody VARCHAR(max)=NULL  
  
  SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/views/MailTemplate/HiringMail.cshtml'  
   AND CompanyID=@CompanyID  
  
    
  DECLARE @EmailSubject VARCHAR(500) = NULL  
  DECLARE @SendEmail VARCHAR(255) = NULL  
  DECLARE @SendCandidateIDs INT = 0  
  DECLARE @RemainingSendEmail VARCHAR(255) = NULL  
  DECLARE @RemainingCandidateIDs INT = 0  
  
  DECLARE @ClientName VARCHAR(255) = NULL  
  DECLARE @HiringManagerName VARCHAR(255) = NULL  
  DECLARE @WorkLocationName VARCHAR(255) = NULL  
  
  DECLARE @StartDate VARCHAR(20);  
  DECLARE @ShiftTimeFrom VARCHAR(20);  
  DECLARE @CandidateName VARCHAR(255) = NULL  
    
  
  DECLARE @FromEmailID INT=0  
  DECLARE @Ext VARCHAR(5)=NULL  
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL  
  DECLARE @CurrentUserName VARCHAR(50)=''  
  DECLARE @LoginUserEmail VARCHAR(50)=''  
  DECLARE @UserCellNo VARCHAR(20)=NULL  
  DECLARE @UserWorkNo VARCHAR(20)=NULL  
    
  SELECT @Ext=Extension,  
   @FromEmailID=FM.FromEmailID,  
   @CurrentUserEmail=FM.Email,  
   @CurrentUserName=UM.DisplayUserName   
   ,@LoginUserEmail=um.UserEmail  
   ,@UserCellNo=um.CellPhone  
   ,@UserWorkNo=um.WorkPhone  
  FROM UserMaster UM WITH(NOLOCK)  
  INNER JOIN UserCompanyTxn uct WITH(NOLOCK)  
   ON uct.UserID=um.UserID   
  INNER JOIN FromEmailMaster FM WITH(NOLOCK)  
   ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1      
   WHERE UM.UserID=@UserID   
   AND uct.ClientAccountTypeID=@ClientAccountTypeID   
   AND uct.CompanyID=@CompanyID  
  
  --CHECK IF EMAIL IS ALREADY SENT OR NOT   
  
    
  select @StartDate=CONVERT(VARCHAR(15),ISNULL(emp.EmploymentStartDate, oam.OfferAcceptedStartDate),101)  
   ,@ShiftTimeFrom=rst.RequirementShiftTimingFrom     
   ,@ClientName=client.ClientName  
   ,@WorkLocationName=ISNULL(clientma.CityName,'')+' '+ISNULL(clientma.StateShortName,'')  
   ,@CandidateName=ISNULL(ISNULL(cm.FirstName,LastName),cm.Email)   
   ,@HiringManagerName= chhm.ClientHiringManagerName  
   ,@RemainingSendEmail = cm.Email  
   ,@RemainingCandidateIDs = CM.CandidateID  
   FROM OfferAcceptedMaster oam WITH(NOLOCK)  
    INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)  
     ON oTxn.OfferAcceptedID=oam.OfferAcceptedID  
    INNER JOIN MultipleSelection ms WITH(NOLOCK)  
     ON ms.MultipleSelectionID=oTxn.MultipleSelectionID  
    INNER JOIN Selection ss WITH(NOLOCK)  
     ON ss.SelectionID=ms.SelectionID  
    INNER JOIN CandidateMaster cm WITH(NOLOCK)  
     ON cm.CandidateID=ss.CandidateID  
      
    INNER JOIN RequirementMaster rm WITH(NOLOCK)  
     ON rm.RequirementID=ss.RequirementID  
    LEFT JOIN RequirementShiftTimings rst WITH(NOLOCK)  
     ON rst.RequirementID=ss.RequirementID  
  
    INNER JOIN ClientMaster client WITH(NOLOCK)  
     ON client.ClientID=rm.ClientID  
    LEFT JOIN ClientAddressTxn clientadd WITH(NOLOCK)  
     ON clientadd.ClientID=client.ClientID  
    LEFT JOIN Beta_vw_AddressDetail clientma WITH(NOLOCK)  
     ON clientma .AddressID=clientadd.AddressID  
  
    LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)  
     ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID  
    LEFT JOIN Employment EMP WITH(NOLOCK)  
     ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID  
    LEFT JOIN EmploymentDetail ED WITH(NOLOCK)  
     ON ED.EmploymentOATXNID=eoTXN.EmploymentOATXNID  
    LEFT JOIN vw_AddressDetail EDA WITH(NOLOCK)  
     ON EDA.AddressID=ED.AddressID  
    LEFT OUTER JOIN(  
    SELECT RequirementID,MAX(ClientHiringManagerID) AS ClientHiringManagerID FROM RequirementHiringManagerTxn WITH(NOLOCK)  
    GROUP BY RequirementID   
    ) HM ON hm.RequirementID=ss.RequirementID  
   LEFT OUTER JOIN ClientHiringManagerMaster chhm WITH(NOLOCK)  
    on chhm.ClientHiringManagerID=hm.ClientHiringManagerID  
   WHERE ss.CompanyID=@CompanyID  
   AND ss.SelectionID=@SelectionID     
    
    
   DECLARE @Emailcc VARCHAR(500)=NULL  
       
   SELECT @Emailcc=keyValue FROM AppConfig (NOLOCK) WHERE KeyText='RCI.Common.HR'  
     AND CompanyID=@ParentCompanyID  
  
  
  
  
   SET @EmailSubject= 'Employment Confirmation - '+ISNULL(@ClientName,'')  
   SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@CandidateName,''))  
   SET @EmailBody=REPLACE(@EmailBody,'#StartDate#',ISNULL(@StartDate,''))  
   SET @EmailBody=REPLACE(@EmailBody,'#ShiftTimingFrom#',ISNULL(@ShiftTimeFrom,''))  
   SET @EmailBody=REPLACE(@EmailBody,'#HiringManagerName#',ISNULL(@HiringManagerName,''))  
   SET @EmailBody=REPLACE(@EmailBody,'#ClientName#',ISNULL(@ClientName,''))  
   SET @EmailBody=REPLACE(@EmailBody,'#ClientAddress#',ISNULL(@WorkLocationName,''))  
     
   SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))  
   SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))  
   SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))  
   --SET @EmailBody=REPLACE(@EmailBody,'#UserWorkPhone#',ISNULL(@UserWorkNo,''))  
   SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#',CASE WHEN @UserWorkNo IS NOT NULL AND @UserWorkNo != '908-704-8843' THEN '<b>Direct Phone : </b>'+@UserWorkNo ELSE '' END)  
      
    
  SELECT   
   EmailBody =@EmailBody  
            ,EmailSubject = @EmailSubject  
            ,EmailFrom = @CurrentUserEmail  
            ,FromEmailID = @FromEmailID  
            ,EmailSentTypeID = 7 -- contract type email to candidate  
   ,EmailTo=@RemainingSendEmail  
            ,RemainingSendEmail=@RemainingSendEmail  
   ,RemainingCandidateIDs=@RemainingCandidateIDs  
   ,SendCandidateEmail=@SendEmail  
   ,SendCandidateIDs=@SendCandidateIDs   
   ,s.CandidateID  
   ,RM.ClientID  
   ,RM.RequirementID  
   ,RM.RequirementCode  
   ,RM.ClientID  
   ,BCCTo=NULL  
   ,CCTo=@Emailcc  
     
  FROM RequirementMaster rm WITH (NOLOCK)  
   INNER JOIN ClientMAster CmM WITH (NOLOCK) ON CmM.ClientID = RM.ClientID  
   INNER JOIN Selection S WITH(NOLOCK) ON S.RequirementID=rm.RequirementID  
  WHERE S.SelectionID = @SelectionID AND S.CompanyID=@CompanyID  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

