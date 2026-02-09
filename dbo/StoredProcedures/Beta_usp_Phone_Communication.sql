

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_Phone_Communication] 

/*
	Author		:	Sweta Rana 
	Created date:	13-11-2018
	Description	:	Requirement OR Candidate Outbox
					
 	Parameters	:	EXEC	 [dbo].[Beta_usp_Phone_Communication] 
						@Flag =null, 
						@PageNo  = 1,  
						@PageSize  = 20,
						@RequirementID = NULL,
						@ID int = NULL,
						@isRangamcares INT=NULL,
						@SearchString varchar(100)
*/

(@Flag     INT = NULL,
 @PageNo   INT = 1,
 @PageSize INT = 20,
 @ID       INT = NULL,
 @RdFrom   INT = 0,
 @isRangamcares INT=NULL,
 @SearchString varchar(100)=NULL)
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
             IF (@RdFrom = 0)
                 BEGIN
                     IF(@Flag = 1)
                         BEGIN
                             -- for requirement Phone
                             SELECT ccTxn.CandidateCallConversationTxnID,
                                    tm.TemplateTitle,
                                    cc.CallSummary			,
                                    --,NULLIF(CONCAT(cc.CallSummary,' ',NULLIF(CONCAT(CC.CallConversationText,' '),' ')),'') as CallSummary
                                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate			,
                                    --,rm.RequirementCode
                                    ccTxn.CandidateID,
                                    ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName			,
                                    --,um.DisplayUserName as CallLogby
                                    Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS CallLogby,
                                    um.UserID AS CallLogByID,
                                    COUNT(1) OVER() AS TotalCount
                             FROM CallConversation cc WITH (nolock)
                                  LEFT JOIN TemplateMaster tm WITH (nolock) ON tm.TemplateID = cc.TemplateID
                                  INNER JOIN CandidateCallConversationTxn ccTxn WITH (nolock) ON ccTxn.CallConversationID = cc.CallConversationID
                                  INNER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ccTxn.CandidateID --inner join RequirementMaster rm with(nolock)
                                  --	on rm.RequirementID=ccTxn.RequirementID
                                  INNER JOIN UserMaster um WITH (nolock) ON um.UserID = ccTxn.UserID

                            WHERE ((
								(
									@SearchString <> ''
									AND @SearchString IS NOT NULL
								)
								AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%')
								)
								OR(					
								(
									@SearchString IS NULL
									OR @SearchString = ''
								)))	
								AND(1=1)						
								
								AND ((ccTxn.RequirementID = @ID AND UM.RoleID <> 23 AND @isRangamcares=0)OR(ccTxn.RequirementID = @ID AND @isRangamcares=1))

                             ORDER BY ccTxn.CandidateCallConversationDate DESC
                             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;
                         END;
                     ELSE
                     IF(@Flag = 2)
                         BEGIN
		  
                             -- for Candidate Phone
                             SELECT ccTxn.CandidateCallConversationTxnID,
                                    tm.TemplateTitle,
                                    cc.CallSummary			,
                                    --,NULLIF(CONCAT(cc.CallSummary,' ',NULLIF(CONCAT(CC.CallConversationText,' '),' ')),'') as CallSummary
                                    FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate,
                                    rm.RequirementID,
                                    rm.RequirementCode			,
                                    --,isnull(cm.FirstName,'')+ ' '+ isnull(cm.LastName,'') as CandidateName
                                    --,um.DisplayUserName as CallLogby
                                    Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS CallLogby,
                                    um.UserID AS CallLogByID,
                                    COUNT(1) OVER() AS TotalCount
                             FROM CallConversation cc WITH (nolock)
                                  LEFT JOIN TemplateMaster tm WITH (nolock) ON tm.TemplateID = cc.TemplateID
                                  INNER JOIN CandidateCallConversationTxn ccTxn WITH (nolock) ON ccTxn.CallConversationID = cc.CallConversationID --inner join CandidateMaster cm with(nolock)
                                  --	on cm.CandidateID=ccTxn.CandidateID
                                  INNER JOIN RequirementMaster rm WITH (nolock) ON rm.RequirementID = ccTxn.RequirementID
                                  INNER JOIN UserMaster um WITH (nolock) ON um.UserID = ccTxn.UserID
       --                      WHERE (ccTxn.CandidateID = @ID
							-- AND UM.RoleID <> 23
							--AND @isRangamcares=0)
							--OR
							--(ccTxn.CandidateID = @ID AND  @isRangamcares=1)

							WHERE ((
								(
									@SearchString <> ''
									AND @SearchString IS NOT NULL
								)
								AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%')
								)
								OR(					
								(
									@SearchString IS NULL
									OR @SearchString = ''
								)))	
								AND(1=1)						
								
								AND ((ccTxn.CandidateID = @ID
							 AND UM.RoleID <> 23
							AND @isRangamcares=0)
							OR
							(ccTxn.CandidateID = @ID AND  @isRangamcares=1))

                             ORDER BY ccTxn.CandidateCallConversationDate DESC
                             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;
                         END;
                 END;
             ELSE
                 BEGIN
		  
                     -- for Candidate Phone
                     SELECT ccTxn.CandidateCallConversationTxnID,
                            tm.TemplateTitle,
                            cc.CallSummary			,
                            --,NULLIF(CONCAT(cc.CallSummary,' ',NULLIF(CONCAT(CC.CallConversationText,' '),' ')),'') as CallSummary
                            FORMAT(ccTxn.CandidateCallConversationDate, 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate,
                            rm.RequirementID,
                            rm.RequirementCode			,
                            --,isnull(cm.FirstName,'')+ ' '+ isnull(cm.LastName,'') as CandidateName
                            --,um.DisplayUserName as CallLogby
                            Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS CallLogby,
                            um.UserID AS CallLogByID,
                            COUNT(1) OVER() AS TotalCount
                     FROM CallConversation cc WITH (nolock)
                          LEFT JOIN TemplateMaster tm WITH (nolock) ON tm.TemplateID = cc.TemplateID
                          INNER JOIN CandidateCallConversationTxn ccTxn WITH (nolock) ON ccTxn.CallConversationID = cc.CallConversationID --inner join CandidateMaster cm with(nolock)
                          --	on cm.CandidateID=ccTxn.CandidateID
                          INNER JOIN RequirementMaster rm WITH (nolock) ON rm.RequirementID = ccTxn.RequirementID
                          INNER JOIN UserMaster um WITH (nolock) ON um.UserID = ccTxn.UserID
                     WHERE
					  --(ccTxn.CandidateID = @ID
       --                    AND UM.RoleID = 23 AND @isRangamcares=0)
						 --  OR
						 --  (ccTxn.CandidateID = @ID AND @isRangamcares=1)

						 ((
								(
									@SearchString <> ''
									AND @SearchString IS NOT NULL
								)
								AND (tm.TemplateTitle LIKE '%' + @SearchString + '%' OR cc.CallSummary LIKE '%' + @SearchString + '%')
								)
								OR(					
								(
									@SearchString IS NULL
									OR @SearchString = ''
								)))	
								AND(1=1)						
								
								AND ((ccTxn.CandidateID = @ID
							 --AND UM.RoleID=23
							AND @isRangamcares=0)
							OR
							(ccTxn.CandidateID = @ID AND  @isRangamcares=1))
						   
                     ORDER BY ccTxn.CandidateCallConversationDate DESC
                     OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

