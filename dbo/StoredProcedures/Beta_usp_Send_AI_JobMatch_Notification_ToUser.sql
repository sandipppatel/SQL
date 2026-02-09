CREATE PROCEDURE [dbo].[Beta_usp_Send_AI_JobMatch_Notification_ToUser] 
--	Author		: Sweta Rana
--	CreatedOn	: 24-7-2019
--	Description	:AI job match email to Accountanager...............				
--	Parameters	: EXEC  [dbo].[Beta_usp_Send_AI_JobMatch_Notification_ToUser] 1,127,27,1

@CandidateID INT=0
,@RequirementID INT=0
,@UserID INT=0
,@ClientAccountTypeID INT =0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		DECLARE @EID INT=0
		DECLARE @CompanyID INT=1
		DECLARE @Template VARCHAR(MAX)=NULL
		DECLARE @SiteUrl VARCHAR(500)
		
		DECLARE @bodyMsg nvarchar(max)
		DECLARE @subject nvarchar(max)
		DECLARE @tableHTML nvarchar(max)
		DECLARE @Table NVARCHAR(MAX) = ''
		
	
	
		SELECT @SiteUrl=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteUrl'

		SELECT @Template=ViewContent,@subject=ViewName
		FROM ViewMaster WITH (NOLOCK) 
		WHERE ViewPath='/Views/MailTemplate/AIJobMatchToUser.cshtml' AND CompanyID=@CompanyID					
	
		IF @Template IS NOT NULL
			BEGIN
		 		SELECT 
					AI.CandidateID
					,AI.Score				
					,CandidateName=ISNULL(CD.FirstName,'')+' '+ISNULL(CD.LastName,'')
					,CandidateSalary=Concat(STR(MaxSalary),'-',cd.PayRateTypeText)
					--,AD.BaseAddress					
					,RM.RequirementCode
					,JTM.JobTitleText
					,Rate.BillRateFromClient
					,Rate.PayRateToCandidate
					,PTM.PayRateTypeText
				INTO #TmpResult  FROM 
				ResumeMatch AI WITH (NOLOCK)	
				INNER JOIN Beta_vw_Candidate_All_Detail CD WITH(NOLOCK) ON CD.CandidateID=AI.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=AI.RequirementID
				LEFT JOIN RequirementRate Rate WITH(NOLOCK) ON Rate.RequirementID=AI.RequirementID
				LEFT JOIN PayRateTypeMaster PTM WITH(NOLOCK) ON PTM.PayRateTypeID =rate.PayRateTypeID
				INNER  JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID								
				where AI.CandidateID=@CandidateID AND AI.RequirementID=@RequirementID
				
			
				IF (SELECT COUNT(0) FROM #TmpResult)>0
					BEGIN
						SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(@CandidateID)))+'">'+ CandidateName+ '</a></td>' +					
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Requirement/Details/'+ltrim(rtrim(str(@RequirementID)))+'">'+ RequirementCode+ '</a></td>' +					
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;">'+ JobTitleText + '</td>' +
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;">'+ LTRIM(RTRIM(STR(BillRateFromClient))) + '</td>' +
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;">'+ LTRIM(RTRIM(STR(PayRateToCandidate)))+ '</td>' +
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;">'+ PayRateTypeText+ '</td>' +					
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;">'+ CandidateSalary + '</td>' +
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ str(Score) + '</td>' +										
							'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Assessment/RequirementWithEmail?ReqIDs='+ltrim(rtrim(str(@RequirementID))) +'&pid=4&cid='+ltrim(rtrim(str(@CandidateID)))+'">submit candidate to New assessment</a></td>' +					
							'</tr>'
						FROM #TmpResult Order by Score DESC
			
						SET @tableHTML =
							N'<table border="1" align="center" cellpadding="2" cellspacing="0" style="font-family: arial,helvetica,sans-serif;text-align: center;margin: 0px;width: -webkit-fill-available;" >' +
							N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Candidate Name</th>
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Job Code</th>
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Job Title</th>
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Bill Rate</th>
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Pay Rate</th>
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Pay Rate Type</th>
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Candidate expected rate</th>
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Score</th>
							<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Action</th></tr>' + @Table +	N'</table>'
				

						SET @Template=Replace(@Template,'#RecordList#',@tableHTML)

						DECLARE @EmailTo VARCHAR(2000)=NULL
						DECLARE @EmailCC VARCHAR(2000)=NULL
						DECLARE @FromEmailID INT=0
				
						DECLARE @CurrentUserEmail VARCHAR(255)=NULL
						DECLARE @CurrentUserName VARCHAR(50)=''
						DECLARE @LoginUserEmail VARCHAR(50)=''

						SELECT
							@FromEmailID=FM.FromEmailID,
							@CurrentUserEmail=FM.Email,
							@CurrentUserName=UM.DisplayUserName 
							,@LoginUserEmail=um.UserEmail
						FROM UserMaster UM WITH(NOLOCK)
						INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = um.UserID
							INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON uct.FromEmailID = FM.FromEmailID
							AND FM.IsActive = 1
						WHERE UM.UserID = 55
						   AND uct.ClientAccountTypeID = 1
						   AND UCT.CompanyID = @CompanyID;


						SELECT  @EmailTo = CONCAT(ISNULL(UMAM.UserEmail,''), ';', ISNULL(UMTL.UserEmail,''))
							FROM RequirementMaster RM WITH (NOLOCK) 
							LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
							LEFT JOIN UserMaster UMAM WITH (NOLOCK) ON UMAM.UserID = RUT.AccountManager
							LEFT JOIN UserMaster UMTL WITH (NOLOCK) ON UMTL.UserID = RUT.TeamLead
						WHERE RM.RequirementID=@RequirementID
						IF(LEN(@EmailTo)>0)
							BEGIN
						
								EXEC Beta_usp_IU_EmailNotificationToUser  
									@EmailTo,
									@EmailCC,
									@CurrentUserEmail,
									@Subject,
									@Template,
									@FromEmailID,
									@UserID,
									@CompanyID,
									@EID OUTPUT
							END
					END
			END
			SELECT @EID
SET NOCOUNT OFF	
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

