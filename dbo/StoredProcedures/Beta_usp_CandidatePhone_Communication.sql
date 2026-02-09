CREATE PROCEDURE [dbo].[Beta_usp_CandidatePhone_Communication]              
/*             
 Author  : Sweta Rana              
 Created date: 29-11-2018             
 Description : Candiate Phone communication              
                  
  Parameters : EXEC  [dbo].[Beta_usp_CandidatePhone_Communication]              
                   
      @PageNo  = 1,               
      @PageSize  = 20             
      @CandidateID int = NULL,             
      @isRangamcares INT=NULL,             
      @SearchString vachar(100)=''             
      @CompanyID INT=0             
             
Update History :-             
------------------------------------------------------------------------------------------------             
SrNo.       UpdatedDate          UpdatedBy                     Description             
1.         31-Oct-2024      Shailesh Desai                CAB ID - 10870             
2.         30-APR-2025      Jaimin Patel                  requirement table added Left join instead of Inner due to just connect functionality   
3.         29-Oct-2025        Final Patel               Update for Handle ReqId 0 or Null for CandidateConnect screen        
*/              
             
(@PageNo   INT = 1,             
 @PageSize INT = 20,             
 @CandidateID  INT = NULL,             
 @isRangamcares bit=NULL,             
 @SearchString varchar(100)=NULL,             
 @CompanyID tinyint=1,             
 @RoleID int=0             
 ,@UserID INT=0             
 ,@isRedeploymentCallAccess bit = 0             
)             
AS             
BEGIN             
    BEGIN TRY             
        SET NOCOUNT ON;             
                          
        DECLARE @Inhouse INT =0             
        DECLARE @InHouseClientID INT=110             
               
        SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)              
            INNER JOIN UserPermission UM WITH(NOLOCK)             
            ON UM.PermissionID=P.PermissionID              
            WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID             
        DECLARE @ParentCompnayID INT= 0;               
        SELECT @ParentCompnayID = KEYValue FROM AppConfig WHERE KeyText='RCI.ParentCompany'           
           
        DECLARE @RedeploymentCallTemplateID INT               
        SELECT @RedeploymentCallTemplateID = KEYValue FROM AppConfig WHERE KeyText='CallConversation.RedeploymentCalls.TemplateID' AND CompanyID=@ParentCompnayID               
             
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
       
        DECLARE @FirstRec INT;             
        SELECT @FirstRec = (@PageNo - 1) * @PageSize;             
             
        IF(@RoleID=23)             
        BEGIN             
            SELECT ccTxn.CandidateCallConversationTxnID,             
                tm.TemplateTitle,             
                cc.CallSummary,                                      
                FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate,             
                rm.RequirementID,             
                rm.RequirementCode,             
                UM.RoleID,             
                UM.DisplayUserName+' X '+ISNULL(um.Extension, '00') AS CallLogby,             
                um.UserID AS CallLogByID,             
                COUNT(1) OVER() AS TotalCount             
            FROM CallConversation cc WITH (NOLOCK)             
                LEFT JOIN TemplateMaster tm WITH (NOLOCK) ON tm.TemplateID = cc.TemplateID             
                INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID              
                LEFT JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = ccTxn.RequirementID             
                INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = ccTxn.UserID             
            WHERE ((             
                (             
                    @SearchString <> ''             
                    AND @SearchString IS NOT NULL             
                )             
                AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%' OR rm.RequirementCode LIKE '%' + @SearchString + '%')             
            )             
            OR (           
                (             
                    @SearchString IS NULL             
                    OR @SearchString = ''             
                )))              
            AND (1=1)                   
            AND ccTxn.CandidateID = @CandidateID             
            AND ccTxn.CompanyID = @CompanyID             
            AND ((@Inhouse > 0 AND 1=1)             
                OR (@Inhouse = 0 AND              
                    (rm.RequirementID IS NULL             
                    OR RM.ClientID <> @InHouseClientID             
                    OR (RM.RequirementID IN (             
                        (SELECT RequirementID FROM RequirementAssignTxn a WHERE a.RequirementID = RM.RequirementID AND a.UserID = @UserID AND a.IsRequirementAssignedActive=1)             
                        UNION SELECT RequirementID FROM RequirementUserTxn a WHERE a.RequirementID = RM.RequirementID AND a.TeamLead = @UserID             
                        UNION SELECT RequirementID FROM RequirementUserTxn a WHERE a.RequirementID = RM.RequirementID AND a.AccountManager = @UserID)             
                    ))))             
            AND ((@isRedeploymentCallAccess = 1 AND 1 = 1) OR (@isRedeploymentCallAccess = 0 AND CC.TemplateID <> @RedeploymentCallTemplateID))      
            AND (           
                (@PermissionID = 0 AND NOT EXISTS (           
                    SELECT 1            
                    FROM CandidateRangamworksTxn cr WITH (NOLOCK)           
                    WHERE cr.CompanyID = ccTxn.CompanyID AND Cr.CandidateID = ccTxn.CandidateID         
                ))           
                OR           
                (@PermissionID > 0 AND 1=1)           
            )     
            ORDER BY ccTxn.CandidateCallConversationDate DESC             
            OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;             
        END             
        ELSE             
        BEGIN             
            IF(@isRangamcares=1)             
            BEGIN             
                SELECT ccTxn.CandidateCallConversationTxnID,             
                    tm.TemplateTitle,             
                    cc.CallSummary,                                      
                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate,             
                    rm.RequirementID,             
                    rm.RequirementCode,             
                    UM.RoleID,             
                    UM.DisplayUserName+' X '+ISNULL(um.Extension, '00') AS CallLogby,             
                    um.UserID AS CallLogByID,             
                    COUNT(1) OVER() AS TotalCount             
                FROM CallConversation cc WITH (NOLOCK)             
                    LEFT JOIN TemplateMaster tm WITH (NOLOCK) ON tm.TemplateID = cc.TemplateID             
                    INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID              
                    LEFT JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = ccTxn.RequirementID             
                    INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = ccTxn.UserID             
                WHERE ((             
                    (             
                        @SearchString <> ''             
                        AND @SearchString IS NOT NULL             
                    )             
                    AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%' OR rm.RequirementCode LIKE '%' + @SearchString + '%')             
                    )             
                    OR (                  
                    (             
                        @SearchString IS NULL             
                        OR @SearchString = ''             
                    )))              
                    AND (1=1)                   
                    AND ccTxn.CandidateID = @CandidateID             
                    AND ccTxn.CompanyID = @CompanyID             
                    AND ((@Inhouse > 0 AND 1=1)             
                        OR (@Inhouse = 0 AND              
                            (rm.RequirementID IS NULL             
                            OR RM.ClientID <> @InHouseClientID             
                            OR (RM.RequirementID IN (             
                                (SELECT RequirementID FROM RequirementAssignTxn a WHERE a.RequirementID = RM.RequirementID AND a.UserID = @UserID AND a.IsRequirementAssignedActive=1)             
                                UNION SELECT RequirementID FROM RequirementUserTxn a WHERE a.RequirementID = RM.RequirementID AND a.TeamLead = @UserID             
                                UNION SELECT RequirementID FROM RequirementUserTxn a WHERE a.RequirementID = RM.RequirementID AND a.AccountManager = @UserID)             
                            ))))             
                    AND ((@isRedeploymentCallAccess = 1 AND 1 = 1) OR (@isRedeploymentCallAccess = 0 AND CC.TemplateID <> @RedeploymentCallTemplateID))     
                    AND (           
                        (@PermissionID = 0 AND NOT EXISTS (           
                            SELECT 1            
                            FROM CandidateRangamworksTxn cr WITH (NOLOCK)           
                            WHERE cr.CompanyID = ccTxn.CompanyID AND Cr.CandidateID = ccTxn.CandidateID         
                        ))           
                        OR           
                        (@PermissionID > 0 AND 1=1)           
                    )     
                    ORDER BY ccTxn.CandidateCallConversationDate DESC             
                    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;             
            END;             
            ELSE             
            BEGIN             
                SELECT ccTxn.CandidateCallConversationTxnID,             
                    tm.TemplateTitle,             
                    cc.CallSummary,             
                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate,             
                    rm.RequirementID,             
                    rm.RequirementCode,             
                    UM.RoleID,             
                    UM.DisplayUserName+' X '+ISNULL(um.Extension, '00') AS CallLogby,             
                    um.UserID AS CallLogByID,             
                    COUNT(1) OVER() AS TotalCount             
                FROM CallConversation cc WITH (NOLOCK)             
                    LEFT JOIN TemplateMaster tm WITH (NOLOCK) ON tm.TemplateID = cc.TemplateID             
                    INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID              
                    LEFT JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = ccTxn.RequirementID             
                    INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = ccTxn.UserID             
                WHERE ((             
                    (       
                        @SearchString <> ''             
                        AND @SearchString IS NOT NULL             
                    )             
                    AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%' OR rm.RequirementCode LIKE '%' + @SearchString + '%')             
                    )             
                    OR (                  
                        (          
                            @SearchString IS NULL             
                            OR @SearchString = ''             
                        )))              
                    AND (1=1)                   
                    AND (ccTxn.CandidateID = @CandidateID AND UM.RoleID <> 23)             
                    AND ccTxn.CompanyID = @CompanyID             
                    AND ((@Inhouse > 0 AND 1=1)             
                        OR (@Inhouse = 0 AND              
                            (rm.RequirementID IS NULL             
                            OR RM.ClientID <> @InHouseClientID             
                            OR (RM.RequirementID IN (             
                                (SELECT RequirementID FROM RequirementAssignTxn a WHERE a.RequirementID = RM.RequirementID AND a.UserID = @UserID AND a.IsRequirementAssignedActive=1)             
                                UNION SELECT RequirementID FROM RequirementUserTxn a WHERE a.RequirementID = RM.RequirementID AND a.TeamLead = @UserID             
                                UNION SELECT RequirementID FROM RequirementUserTxn a WHERE a.RequirementID = RM.RequirementID AND a.AccountManager = @UserID)             
                            ))))             
                    AND ((@isRedeploymentCallAccess = 1 AND 1 = 1) OR (@isRedeploymentCallAccess = 0 AND CC.TemplateID <> @RedeploymentCallTemplateID))      
                    AND (           
                        (@PermissionID = 0 AND NOT EXISTS (           
                            SELECT 1            
                            FROM CandidateRangamworksTxn cr WITH (NOLOCK)           
                            WHERE cr.CompanyID = ccTxn.CompanyID AND Cr.CandidateID = ccTxn.CandidateID         
                        ))           
                        OR           
                        (@PermissionID > 0 AND 1=1)           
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

