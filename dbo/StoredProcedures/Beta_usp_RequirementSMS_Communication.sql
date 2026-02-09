        
CREATE PROCEDURE [dbo].[Beta_usp_RequirementSMS_Communication]         
/*        
 Author  : Sweta Rana        
 Created date: 19-11-2018        
 Description : Requirement SMS        
             
  Parameters : EXEC  [dbo].[Beta_usp_RequirementSMS_Communication]         
      @CompanyID =1,        
      @PageNo  = 1,          
      @PageSize  = 20,              
      @RequirementID  = 46050,        
      @IsRangamCares =1,        
      @SearchString ='',        
      @RoleID=23        
        
Update History :-          
------------------------------------------------------------------------------------------------          
SrNo.     UpdatedDate        UpdatedBy                     Description          
1.        04-SEPT-2025      Haresh Kyada                  RangamWorks Group policy apply for role           
  --2.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons      
  --3.   01-OCT-2025  Haresh Kyada    Remove Hide RW Candidate due to security reasons      
*/        
        
(        
 @CompanyID tinyint=1,        
 @IsRangamCares bit=0,        
 @PageNo INT = 1,          
 @PageSize INT = 20,        
 @RequirementID int= NULL,        
 @SearchString varchar(100)=NULL,        
 @RoleID int=0,        
 @UserID INT=0)        
         
AS        
        
BEGIN        
  BEGIN TRY        
    SET NOCOUNT ON        
 DECLARE @PermissionID INT;          
   SELECT @PermissionID = PermissionID          
 FROM UserPermission WITH (NOLOCK)          
 WHERE UserID = @UserID          
   AND PermissionID = (          
   SELECT KeyValue          
   FROM AppConfig WITH (NOLOCK)          
   WHERE KeyText = 'RangamWorks-Groups'          
   );          
    SET @PermissionID = ISNULL(@PermissionID, 0);         
           
        
 DECLARE @FirstRec INT          
 SELECT @FirstRec = (@PageNo - 1) * @PageSize          
 IF(@RoleID=23)        
  BEGIN        
  SELECT SMS.SMSID,        
  SMS.RequirementID           
   ,sms.SMSBody        
   ,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate        
   ,sms.CandidateID        
   ,ISNULL(NULLIF(CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' ')),''),cm.Email)AS CandidateName        
   ,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END        
   ,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END        
   ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby        
   ,um.UserID as SMSLogByID        
   ,um.RoleID        
    ,COUNT(1) over() as TotalCount           
  FROM SMSMaster SMS WITH(NOLOCK)            
   INNER JOIN CandidateMaster cm WITH(NOLOCK)        
    ON cm.CandidateID=SMS.CandidateID           
   INNER JOIN UserMaster um WITH(NOLOCK)        
    ON um.UserID=SMS.UserID        
  WHERE SMS.RequirementID=@RequirementID AND        
  ((        
    (        
     @SearchString <> ''        
     AND @SearchString IS NOT NULL        
     )        
    AND sms.SMSBody LIKE '%' + @SearchString + '%'         
    )        
   OR (        
    (        
     @SearchString IS NULL        
     OR @SearchString = ''        
     )        
    AND (1 = 1)        
    ))        
    AND        
          
          
   SMS.CompanyID=@CompanyID        
  AND (          
        (@PermissionID = 0 AND NOT EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
            WHERE cr.CandidateID = cm.CandidateID          
              AND cr.CompanyID = cm.CompanyID          
        ))          
        OR          
        (@PermissionID > 0 AND EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
            WHERE cr.CandidateID = cm.CandidateID          
              AND cr.CompanyID = cm.CompanyID          
        ))          
  )              
   Order by SMS.SMSID desc          
   OFFSET @FirstRec Rows          
  FETCH NEXT @PageSize ROWS ONLY;          
  END        
         
 ELSE        
  BEGIN        
  IF (@IsRangamCares = 0)        
  BEGIN        
          
  -- for requirement SMS        
  SELECT SMS.SMSID,        
  SMS.RequirementID           
   ,sms.SMSBody        
   ,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate        
   ,sms.CandidateID        
   ,ISNULL(NULLIF(CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' ')),''),cm.Email)AS CandidateName        
   ,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END        
   ,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END        
   ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby        
   ,um.UserID as SMSLogByID        
   ,um.RoleID        
    ,COUNT(1) over() as TotalCount           
  FROM SMSMaster SMS WITH(NOLOCK)            
   INNER JOIN CandidateMaster cm WITH(NOLOCK)        
    ON cm.CandidateID=SMS.CandidateID           
   INNER JOIN UserMaster um WITH(NOLOCK)        
    ON um.UserID=SMS.UserID        
  WHERE SMS.RequirementID=@RequirementID AND        
  ((        
    (        
     @SearchString <> ''        
     AND @SearchString IS NOT NULL        
     )        
    AND sms.SMSBody LIKE '%' + @SearchString + '%'         
    )        
   OR (        
    (        
     @SearchString IS NULL        
     OR @SearchString = ''        
     )        
    AND (1 = 1)        
    ))        
    AND        
          
          
   SMS.CompanyID=@CompanyID        
  AND UM.RoleID <> 23        
  AND (          
        (@PermissionID = 0 AND NOT EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
            WHERE cr.CandidateID = cm.CandidateID          
              AND cr.CompanyID = cm.CompanyID          
        ))          
        OR          
        (@PermissionID > 0 AND EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
            WHERE cr.CandidateID = cm.CandidateID          
              AND cr.CompanyID = cm.CompanyID          
        ))          
  )              
   Order by SMS.SMSID desc          
   OFFSET @FirstRec Rows          
  FETCH NEXT @PageSize ROWS ONLY;          
    END        
 ELSE         
 BEGIN        
          
  -- for requirement SMS        
  SELECT SMS.SMSID ,        
  SMS.RequirementID          
   ,sms.SMSBody        
   ,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate        
   ,sms.CandidateID        
   ,ISNULL(NULLIF(CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' ')),''),cm.Email)AS CandidateName        
   ,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END        
   ,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END        
   ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby        
   ,um.UserID as SMSLogByID        
   ,um.RoleID        
    ,COUNT(1) over() as TotalCount           
  FROM SMSMaster SMS WITH(NOLOCK)            
   INNER JOIN CandidateMaster cm WITH(NOLOCK)        
    ON cm.CandidateID=SMS.CandidateID           
   INNER JOIN UserMaster um WITH(NOLOCK)        
    ON um.UserID=SMS.UserID        
  WHERE         
  SMS.RequirementID=@RequirementID AND        
  ((        
    (        
     @SearchString <> ''        
     AND @SearchString IS NOT NULL        
     )        
    AND sms.SMSBody LIKE '%' + @SearchString + '%'         
    )        
   OR (        
    (        
     @SearchString IS NULL        
     OR @SearchString = ''        
     )        
    AND (1 = 1)        
    ))        
    AND            
   SMS.CompanyID=@CompanyID        
   AND (          
        (@PermissionID = 0 AND NOT EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
            WHERE cr.CandidateID = cm.CandidateID          
              AND cr.CompanyID = cm.CompanyID          
        ))          
        OR          
 (@PermissionID > 0 AND EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
            WHERE cr.CandidateID = cm.CandidateID          
              AND cr.CompanyID = cm.CompanyID          
        ))          
  )        
  Order by SMS.SMSID desc          
  OFFSET @FirstRec Rows          
  FETCH NEXT @PageSize ROWS ONLY;          
    END        
 END        
      
  END TRY        
  BEGIN CATCH        
    EXEC uspErrorHandling        
  END CATCH;        
END

GO

