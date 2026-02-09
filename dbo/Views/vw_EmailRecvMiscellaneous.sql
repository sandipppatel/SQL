




CREATE VIEW [dbo].[vw_EmailRecvMiscellaneous]
  as
  SELECT
			ERM.EmailReceiveFromSvcID,
			0 as Unread,
			0 as Replay
			--EMailUR.Unread ,
			--EMailRp.Replay,
			----(SELECT max(ERAF.EmailReceiveFromSvcID) FROM 
			----		  EmailReceiveFromSvcACKFlag ERAF 
			----		  where (AcknowledgeFlag is null or AcknowledgeFlag=0) and
			----		   ERAF.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
			----		)  Unread,
			
			----(SELECT max(b.EmailSendReceiveTxnID) FROM 
			----	   EmailSendReceiveTxn b WITH (NOLOCK)					
			----	  WHERE EmailStatusID = 1 
			----	  and b.EmailReceiveFromSvcID= erm.EmailReceiveFromSvcID) Replay
			
			
			--CompanyID
			--ERM.EmailBody,
			--ERM.emailsubject,
			--ERM.emailto,
			--ERM.emailFrom 
		  FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
		 -- LEFT OUTER JOIN 
		 -- (
			--SELECT 1 AS num,
			--COUNT(1) Replay
			--  FROM EmailReceiveFromSvcMaster a WITH (NOLOCK)
			--  INNER JOIN EmailSendReceiveTxn b WITH (NOLOCK) ON a.EmailReceiveFromSvcID = b.EmailReceiveFromSvcID
			--  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK) ON a.EmailReceiveFromSvcID = ERFSR.EmailReceiveFromSvcID 	
			--  WHERE EmailStatusID = 1 AND (ERFSR.Requirementid is null or  ERFSR.Requirementid = '')
				
			--) EMailRP  ON EMailRP.num = 1
		 -- LEFT OUTER JOIN 
			--  (
			--	 SELECT 1 as num, COUNT(1) Unread FROM EmailReceiveFromSvcMaster  a WITH (NOLOCK)  
			--			LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK)
			--							ON ERFSR.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID
			--				Where 	(ERFSR.Requirementid is null or  ERFSR.Requirementid = '')
			--				AND NOT EXISTS (SELECT 1
			--						  FROM  EmailReceiveFromSvcACKFlag bb WITH (NOLOCK)
			--						  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK)
			--									ON ERFSR.EmailReceiveFromSvcID = bb.EmailReceiveFromSvcID
			--						  WHERE AcknowledgeFlag = 1 and  (ERFSR.Requirementid IS NULL OR  ERFSR.Requirementid = '')
			--						  AND bb.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID)
			--				 AND CompanyID = 1
			--				 AND (  (a.EmailFolderID = 48 OR a.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21) or a.EmailFolderID is null)
			--		)		
			--	) EMailUR ON EMailUR.num = 1
			LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR1 WITH (NOLOCK) ON ERFSR1.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		     WHERE (ERFSR1.RequirementID is null or ERFSR1.RequirementID = '')
				AND (ERM.EmailFolderID = 48 OR ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21) or ERM.EmailFolderID is null)

GO

