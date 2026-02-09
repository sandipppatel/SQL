

CREATE PROCEDURE [dbo].[usp_Service_GetEmailToCandidate]
-- =============================================
-- Author:		nikita
-- Create date: 22-09-2015
-- Description:get GetEmailToCandidate by Id to genrate EmailToCandidateSend template
-- Parameters	:	Exec [usp_Service_GetEmailToCandidate] 1200546
-- Add the parameters for the stored procedure here	
-- =============================================
/* 
Changed History
SrNo	Updated Date	Updated By			DESC
1		11-July-2023	Sandip Patel.		Added Code to Email Attachment for getting only attached racords. Code is "AND AttachmentName IS NOT NULL AND LTRIM(RTRIM(AttachmentName)) <> ''"
2		12-Dec-2023		Sandip Patel.		Add Logic for Display 'Rangam Jobs' when email sent by userid 1560 and marketing email type.
*/

	@ID INT=0 
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	

		--Remove BlackListed and Unsubscribe flag Candidate Email  from EmailTo
		--IF Exist in EmailTo string
		
		DECLARE @emailTo VARCHAR(max), @EmailSentTypeID int = 0;

		SELECT @emailto=EmailTo, @EmailSentTypeID= EmailSentTypeID
			FROM EmailToCandidate erm WITH (NOLOCK)				
				WHERE erm.EmailToCandidateID=@ID
		
		--ADD LAST CHAR SEMICOLON BY DEFAULT REMOVE LAST EMAIL IF UNSUBSCRIBE OR BLACK LISTED
		SET @emailTo=@emailTo +';'
		
		IF Exists (Select 1 from EmailToCandidate etm where etm.EmailToCandidateID = @ID and EmailSentTypeID = 2)
		  BEGIN

			   SELECT  @emailTo=REPLACE(@emailto,cm.Email+';','') FROM EmailToCandidateTxn ectxn WITH (NOLOCK)		 	
				  inner join CandidateMaster CM With(NOLOCK) ON CM.CandidateID = ectxn.CandidateID
				  WHERE  ectxn.EmailToCandidateID=@ID
				  and (cm.CandidateID  in 
					  (SELECT CandidateID FROM CandidateFlag cf WITH(NOLOCK) WHERE FlagID in(8,11))
				    OR
					   exists (Select 1 from vw_HiredCandidateList h where h.CandidateID  = cm.CandidateID))
		  END
		 ELSE 
		  BEGIN
			  IF NOT Exists (Select 1 from EmailToCandidate etm where etm.EmailToCandidateID = @ID and EmailSentTypeID = 14)
			  BEGIN
				SELECT  @emailTo=REPLACE(@emailto,cm.Email+';','') FROM EmailToCandidateTxn ectxn WITH (NOLOCK)		 	
				  inner join CandidateMaster CM With(NOLOCK) ON CM.CandidateID = ectxn.CandidateID
				  WHERE  ectxn.EmailToCandidateID=@ID
				  and cm.CandidateID  in  
				   (SELECT CandidateID FROM CandidateFlag cf WITH(NOLOCK) WHERE FlagID in(8,11))
			  END
		  END 
		--REMOVE LAST SEMICOLON ADDED PREVIOUS BY DEFAULT
		
		SET @emailTo=CASE WHEN right(RTRIM(@emailTo),1) = ';' THEN
							SUBSTRING(RTRIM(@emailTo),1,LEN(RTRIM(@emailTo))-1)
						ELSE 
							@emailTo 
						END 


		 select erm.EmailToCandidateID
				,erm.FromEmailID
				,EmailTo=@emailTo	
				,erm.EmailSubject
				,erm.EmailBody
				,erm.EmailSentDate
				,erm.EmailSentTypeID		
				,erm.RequirementID
				--,erm.FromEmailID
				,cc.CCTo as CC
				,bcc.BCCTo as BCC
				,EmailFrom=FEM.Email
				,FEM.Email
				--,FEM.UserName
				,UserName=CASE WHEN CSM.CompanyServerID=2 THEN  CASE WHEN @ID % 10 = 0 THEN 'spstaffing@rangam.com'
							WHEN @ID % 10 = 1 THEN 'spstaffingone@rangam.com' 
							WHEN @ID % 10 = 2 THEN 'spstaffingtwo@rangam.com' 
							WHEN @ID % 10 = 3 THEN 'spstaffingthree@rangam.com'
							WHEN @ID % 10 = 4 THEN 'spstaffingfour@rangam.com' 
							WHEN @ID % 10 = 5 THEN 'spstaffing@rangam.com' 
							WHEN @ID % 10 = 6 THEN 'spstaffingone@rangam.com' 
							WHEN @ID % 10 = 7 THEN 'spstaffingtwo@rangam.com'  
							WHEN @ID % 10 = 8 THEN 'spstaffingthree@rangam.com' 
							WHEN @ID % 10 = 9 THEN 'spstaffingfour@rangam.com'  
						END 
					ELSE 
						FEM.UserName END 
				
				,FEM.Password
				,CSM.ServerName
				,CSM.Port
				,CSM.IsSSLRequired
				--,DisplayName=UM.DisplayUserName
				--,DisplayName=case when fem.ClientAccountTypeID=2 then 'SourcePros' else 
				--	'Rangam Consultants Inc.' end 
				,DisplayName=
					CASE WHEN  erm.EmailSentTypeID = 2 and erm.UserID = 1560
						THEN	'Rangam Jobs'
						ELSE 
							case when  UM.DisplayUserName is null then 
									 case WHEN fem.ClientAccountTypeID=1 AND CSM.CompanyServerID=2 
											THEN 'Rangam Consultants Inc.'
										WHEN fem.ClientAccountTypeID=2  AND CSM.CompanyServerID=5 
											THEN 'SourcePros'
										WHEN fem.ClientAccountTypeID=1  AND CSM.CompanyServerID=5 
											THEN 'TalentArbor'
										END
								  ELSE
									 um.DisplayUserName
								  END
						  END 

						  --case when  UM.DisplayUserName is null then 
								--	 case when fem.ClientAccountTypeID=1
								--		then 'Rangam Consultants Inc.'
								--	 else 
								--		case when fem.ClientAccountTypeID=2 then
								--		'SourcePros'
								--		end
								--	 end
								--  else
								--	 um.DisplayUserName
								--  end


				,0 as EmailReceiveFromSvcID
				--=(select top 1 c.EmailReceiveFromSvcID					 
				--	from EmailSendReceiveTxn c WITH (NOLOCK)
				--		where c.EmailToCandidateID = erm.EmailToCandidateID)
			
			FROM Replica_EmailToCandidate erm WITH (NOLOCK)				
				Left  join FromEmailMaster FEM WITH (NOLOCK) on erm.FromEmailID = FEM.FromEmailID
				Left Join UserMaster UM WITH (NOLOCK) ON UM.UserID = FEM.UserID
				Left Join CompanyServerMaster CSM WITH(NOLOCK) ON CSM.CompanyServerID = FEM.CompanyServerID 
				left join Replica_EmailToCandidateBCC bcc WITH (NOLOCK) on bcc.EmailToCandidateID = erm.EmailToCandidateID
				left join Replica_EmailToCandidateCC cc WITH (NOLOCK) on cc.EmailToCandidateID = erm.EmailToCandidateID				
			WHERE erm.EmailToCandidateID=@ID
	
		SELECT c.EmailToCandidateAttachmentID
				,c.EmailToCandidateID
				,c.AttachmentName
				,c.DocumentExtension
				,c.DocumentType
				,c.CreatedModifiedDate,c.AttachedDocument 
			from Replica_EmailToCandidateAttachment c WITH (NOLOCK)
				where c.EmailToCandidateID =@ID
				AND AttachmentName IS NOT NULL AND LTRIM(RTRIM(AttachmentName)) <> ''
	
		Select ectxn.CandidateID
				--,ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), '') AS  CandidateName 
				,ISNULL(CM.FirstName,'') AS  CandidateName 
				,cm.Email
				,PhoneNumber=isnull(isnull(cm.Mobile,cm.home),cm.work),CM.Home,cm.Mobile,cm.Work
				,case when (Select max(cf.flagID) from CandidateFlag cf WITH(NOLOCK)
					where cf.CandidateID=CM.CandidateID and cf.FlagID in (8,11)) is null OR @EmailSentTypeID = 14 then 1 else 0
				end as SendMail
				,ectxn.EmailToCandidateTxnID
				,SS.SelectionID
			from Replica_EmailToCandidateTxn ectxn
					inner join CandidateMaster CM With(NOLOCK) ON CM.CandidateID = ectxn.CandidateID
					Inner join Replica_EmailToCandidate ec With(NOLOCK) ON ec.EmailToCandidateID = ectxn.EmailToCandidateID
					LEFT Join Selection SS With(NOLOCK) ON SS.CandidateID = ectxn.CandidateID AND SS.RequirementID = ec.RequirementID
				where ectxn.EmailToCandidateID =@ID
				
	
	END TRY       
	  BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

