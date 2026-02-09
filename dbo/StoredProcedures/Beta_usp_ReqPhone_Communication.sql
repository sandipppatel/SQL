---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_ReqPhone_Communication] 

/*
	Author		:	Sweta Rana 
	Created date:	26-11-2018
	Description	:	Requirement 
					
 	Parameters	:	EXEC	 [dbo].[Beta_usp_ReqPhone_Communication] 
						
						@PageNo  = 1,  
						@PageSize  = 20,
						@RequirementID = 46050,
						@isRangamcares =1,
						@SearchString ='',
						@CompanyID=1
*/

(@PageNo   INT = 1,
 @PageSize INT = 20,
 @RequirementID  INT = NULL,
 @isRangamcares bit=0,
 @SearchString varchar(100)=NULL,
 @CompanyID tinyint=0,
 @RoleID int=0)
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
			 IF(@RoleID=23)
			 BEGIN
			  SELECT ccTxn.CandidateCallConversationTxnID,
							 S.SelectionID,
                                    tm.TemplateTitle,
                                    cc.CallSummary			,      
                                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate			,
                                    ccTxn.CandidateID,
                                    ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName			,
                                    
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
								AND UM.RoleID=@RoleID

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
                                    cc.CallSummary			,      
                                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate			,
                                    ccTxn.CandidateID,
                                    ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName			,
                                    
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

                             ORDER BY ccTxn.CandidateCallConversationDate DESC
                             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;
                         END;
					ELSE
						 BEGIN
							
                             -- for requirement Phone
                             SELECT ccTxn.CandidateCallConversationTxnID,
							 S.SelectionID,
                                    tm.TemplateTitle,
                                    cc.CallSummary			,
                                    
                                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate			,
                                   
                                    ccTxn.CandidateID,
                                    ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName			,
                                   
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

