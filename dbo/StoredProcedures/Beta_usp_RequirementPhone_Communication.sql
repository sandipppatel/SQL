        
CREATE PROCEDURE [dbo].[Beta_usp_RequirementPhone_Communication]       
      
/*      
 Author  : Sweta Rana       
 Created date: 26-11-2018      
 Description : Requirement       
           
  Parameters : EXEC  [dbo].[Beta_usp_RequirementPhone_Communication]       
            
      @PageNo  = 1,        
      @PageSize  = 20,      
      @RequirementID = 46050,      
      @isRangamcares =1,      
      @SearchString ='',      
      @CompanyID=1      
      
Update History :-      
------------------------------------------------------------------------------------------------      
SrNo.  UpdatedDate        UpdatedBy                     Description      
1.     31-Oct-2024  Shailesh Desai                CAB ID - 10870      
2.     04-SEPT-2025  Haresh Kyada                  RangamWorks Group policy apply for role       
--3.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons    
--4.   01-OCT-2025  Haresh Kyada    Remove Hide RW Candidate due to security reasons  
*/      
      
(@PageNo   INT = 1,      
 @PageSize INT = 20,      
 @RequirementID  INT = NULL,      
 @isRangamcares bit=0,      
 @SearchString varchar(100)=NULL,      
 @CompanyID tinyint=0,      
 @RoleID int=0,      
 @isRedeploymentCallAccess bit = 1,    
 @UserID INt=0    
 )      
AS      
     BEGIN      
         BEGIN TRY      
            SET NOCOUNT ON;      
            DECLARE @FirstRec INT;      
       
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
       
    
   DECLARE @RedeploymentCallTemplateID INT      
   SELECT @RedeploymentCallTemplateID = KEYValue FROM AppConfig WHERE KeyText='CallConversation.RedeploymentCalls.TemplateID' AND CompanyID=@CompanyID      
      
   SELECT @FirstRec = (@PageNo - 1) * @PageSize;      
   IF(@RoleID=23)      
    BEGIN      
     SELECT ccTxn.CandidateCallConversationTxnID,      
      S.SelectionID,      
                        tm.TemplateTitle,      
                        cc.CallSummary   ,            
                        FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate   ,      
                        ccTxn.CandidateID,      
                        ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName   ,      
                        Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS CallLogby,      
                        um.UserID AS CallLogByID,      
      UM.RoleID,      
                        COUNT(1) OVER() AS TotalCount      
                        FROM CallConversation cc WITH (nolock)      
                        LEFT JOIN TemplateMaster tm WITH (nolock) ON tm.TemplateID = cc.TemplateID      
                        INNER JOIN CandidateCallConversationTxn ccTxn WITH (nolock) ON ccTxn.CallConversationID = cc.CallConversationID      
                        INNER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ccTxn.CandidateID               
      INNER JOIN UserMaster um WITH (nolock) ON um.UserID = ccTxn.UserID               
      INNER JOIN Selection S WITH (nolock) on S.RequirementID=@RequirementID AND S.CandidateID=cm.CandidateID     
                            WHERE ((      
      (      
       @SearchString <> ''      
       AND @SearchString IS NOT NULL      
      )      
      AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%' OR  (ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email)) Like '%' + @SearchString + '%' )      
      )      
      OR(           
      (      
       @SearchString IS NULL      
       OR @SearchString = ''      
      )))       
      AND(1=1)            
  AND ccTxn.RequirementID = @RequirementID       
      AND ccTxn.CompanyID=@CompanyID      
      AND ((@isRedeploymentCallAccess = 1 AND 1 = 1) OR (@isRedeploymentCallAccess = 0 AND CC.TemplateID <> @RedeploymentCallTemplateID))    
      AND (      
      (@PermissionID = 0 AND NOT EXISTS (      
       SELECT 1       
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
       WHERE cr.CandidateID = ccTxn.CandidateID      
         AND cr.CompanyID = ccTxn.CompanyID      
      ))      
      OR      
      (@PermissionID > 0 AND EXISTS (      
       SELECT 1       
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
       WHERE cr.CandidateID = ccTxn.CandidateID      
         AND cr.CompanyID = ccTxn.CompanyID      
      ))      
      )           
                             ORDER BY ccTxn.CandidateCallConversationDate DESC      
            OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;      
    END      
    ELSE      
    BEGIN      
      
     IF(@isRangamcares=1)      
                         BEGIN      
                             -- for requirement Phone      
                             SELECT ccTxn.CandidateCallConversationTxnID,      
      S.SelectionID,      
                                    tm.TemplateTitle,      
                                    cc.CallSummary   ,            
                                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate   ,      
                                    ccTxn.CandidateID,      
                                    ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName   ,      
                                          
                                    Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS CallLogby,      
                                    um.UserID AS CallLogByID,      
         UM.RoleID,      
                                    COUNT(1) OVER() AS TotalCount      
                             FROM CallConversation cc WITH (nolock)      
                                  LEFT JOIN TemplateMaster tm WITH (nolock) ON tm.TemplateID = cc.TemplateID      
                                  INNER JOIN CandidateCallConversationTxn ccTxn WITH (nolock) ON ccTxn.CallConversationID = cc.CallConversationID      
                                  INNER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ccTxn.CandidateID                                        
                                  INNER JOIN UserMaster um WITH (nolock) ON um.UserID = ccTxn.UserID               
        INNER JOIN Selection S WITH (nolock) on S.RequirementID=@RequirementID AND S.CandidateID=cm.CandidateID      
      
                            WHERE ((      
        (      
         @SearchString <> ''      
         AND @SearchString IS NOT NULL      
        )      
        AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%' OR  (ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email)) Like '%' + @SearchString + '%' )      
        )      
        OR(           
        (      
         @SearchString IS NULL      
         OR @SearchString = ''      
        )))       
        AND(1=1)            
        AND ccTxn.RequirementID = @RequirementID       
        AND ccTxn.CompanyID=@CompanyID              
        AND ((@isRedeploymentCallAccess = 1 AND 1 = 1) OR (@isRedeploymentCallAccess = 0 AND CC.TemplateID <> @RedeploymentCallTemplateID))    
  AND (      
        (@PermissionID = 0 AND NOT EXISTS (      
            SELECT 1       
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
            WHERE cr.CandidateID = ccTxn.CandidateID      
              AND cr.CompanyID = ccTxn.CompanyID      
        ))      
        OR      
        (@PermissionID > 0 AND EXISTS (      
            SELECT 1       
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
            WHERE cr.CandidateID = ccTxn.CandidateID      
              AND cr.CompanyID = ccTxn.CompanyID      
        ))      
  )         
                             ORDER BY ccTxn.CandidateCallConversationDate DESC      
                             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;      
                         END;      
     ELSE      
       BEGIN      
             
                       -- for requirement Phone      
                             SELECT ccTxn.CandidateCallConversationTxnID,      
        S.SelectionID,      
                                    tm.TemplateTitle,      
                                    cc.CallSummary   ,      
                                          
                                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate   ,      
                                         
                                    ccTxn.CandidateID,      
                                    ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName   ,      
                                         
                                    Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS CallLogby,      
                                    um.UserID AS CallLogByID,      
         UM.RoleID,      
                                    COUNT(1) OVER() AS TotalCount      
                             FROM CallConversation cc WITH (nolock)      
                                  LEFT JOIN TemplateMaster tm WITH (nolock) ON tm.TemplateID = cc.TemplateID      
                                  INNER JOIN CandidateCallConversationTxn ccTxn WITH (nolock) ON ccTxn.CallConversationID = cc.CallConversationID      
                                  INNER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ccTxn.CandidateID       
                                  INNER JOIN UserMaster um WITH (nolock) ON um.UserID = ccTxn.UserID      
          INNER JOIN Selection S WITH (nolock) on S.RequirementID=@RequirementID AND S.CandidateID=cm.CandidateID      
      
                            WHERE ((      
        (      
         @SearchString <> ''      
         AND @SearchString IS NOT NULL      
        )      
        AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%' OR  (ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email)) Like '%' + @SearchString + '%' )      
        )      
        OR(           
        (      
         @SearchString IS NULL      
         OR @SearchString = ''      
        )))       
        AND(1=1)      
        AND             
        ccTxn.RequirementID = @RequirementID AND UM.RoleID <> 23      
        AND ccTxn.CompanyID=@CompanyID              
        AND ((@isRedeploymentCallAccess = 1 AND 1 = 1) OR (@isRedeploymentCallAccess = 0 AND CC.TemplateID <> @RedeploymentCallTemplateID))    
  AND (      
        (@PermissionID = 0 AND NOT EXISTS (      
            SELECT 1       
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
            WHERE cr.CandidateID = ccTxn.CandidateID      
              AND cr.CompanyID = ccTxn.CompanyID      
        ))      
        OR      
        (@PermissionID > 0 AND EXISTS (      
            SELECT 1       
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
            WHERE cr.CandidateID = ccTxn.CandidateID      
              AND cr.CompanyID = ccTxn.CompanyID      
        ))      
  )          
                             ORDER BY ccTxn.CandidateCallConversationDate DESC      
                             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;      
                         END;      
   END      
           
      
                           
                 
         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
         END CATCH;      
     END;

GO

