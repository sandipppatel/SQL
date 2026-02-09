


CREATE VIEW [dbo].[vw_EmailRecvMiscellaneous_Count]
as 
SELECT
		
			EMailUR.Unread ,
			EMailRp.Replay,
			EmailTotalCount.TotalCount	
		
		from (
			SELECT 1 AS num,
			COUNT(1) Replay
			  FROM EmailReceiveFromSvcMaster a WITH (NOLOCK)
			  INNER JOIN EmailSendReceiveTxn b WITH (NOLOCK) ON a.EmailReceiveFromSvcID = b.EmailReceiveFromSvcID
			  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK) ON a.EmailReceiveFromSvcID = ERFSR.EmailReceiveFromSvcID 	
			  WHERE EmailStatusID = 1 AND (ERFSR.Requirementid is null) 
				
			) EMailRP 
		  LEFT OUTER JOIN 
			  (
				 SELECT 1 as num, COUNT(1) Unread FROM EmailReceiveFromSvcMaster  a WITH (NOLOCK)  
						LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK)
										ON ERFSR.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID
							Where 	(ERFSR.Requirementid is null ) 
							AND NOT EXISTS (SELECT 1
									  FROM  EmailReceiveFromSvcACKFlag bb WITH (NOLOCK)
									  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK)
												ON ERFSR.EmailReceiveFromSvcID = bb.EmailReceiveFromSvcID
									  WHERE AcknowledgeFlag = 1 and  (ERFSR.Requirementid IS NULL ) 
									  AND bb.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID)
							 AND a.CompanyID = 1
							 AND (  (a.EmailFolderID = 48 OR a.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21) or a.EmailFolderID is null)
					)		
				) EMailUR ON EMailUR.num = 1
				LEFT OUTER JOIN
				(
				select Count(1) as TotalCount, 1 as nn
				from EmailReceiveFromSvcMaster a WITH (NOLOCK)
				LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK) ON a.EmailReceiveFromSvcID = ERFSR.EmailReceiveFromSvcID 	
WHERE ERFSR.RequirementID is null
AND (a.EmailFolderID = 48 OR a.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21) or a.EmailFolderID is null)
				) EmailTotalCount on nn = 1

GO

