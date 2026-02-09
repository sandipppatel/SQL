
CREATE PROCEDURE [Usp_Service_SupervisorAndWorkLocation_To_RangamCares]
/*
	Author		:	SHAILESH DESAI 
	Update date	:	28-AUG-2019
	Description	:	Get the consultants List for Supervisor And WorkLocation Details Blank after send notification
 	Parameters	:	Exec [Usp_Service_SupervisorAndWorkLocation_To_RangamCares]
*/
AS
BEGIN
	BEGIN TRY
--		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		-- The # of rows affected ny the different commands
		-- does not interest the application, so turn NOCOUNT ON
		SET NOCOUNT ON
				
		
		DECLARE @SiteUrl VARCHAR(500)
		SELECT @SiteUrl=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='SiteURL.CRA'
		DECLARE @ActionName VARCHAR(50)='Acknowledge/SupervisorAndWorkDetails?key=';
		DECLARE @bodyMsg nvarchar(max)
		DECLARE @subject nvarchar(max)
		DECLARE @tableHTML nvarchar(max)
		DECLARE @Table NVARCHAR(MAX) = ''

		;WITH CTT as (
					SELECT distinct EOAt.EmploymentOATXNID					
                    ,cm.Email
                    ,cm.CandidateID
                    ,cm.FirstName
					,DisplayUserName=isnull(um.DisplayUserName,'Hetal')
                    ,UserEmail=isnull(um.UserEmail,'hetal@rangam.com')
                    ,DayDiff=DATEDIFF(day,ee.EmploymentStartDate,GETDATE())
					,@SiteUrl as SiteUrl
					,@ActionName as ActionName
					,rm.RequirementCode
					,cl.ClientName
                      FROM EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK)
                           INNER JOIN Employment EE WITH(NOLOCK)
                                 ON EE.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)
                                 ON ESD.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentDetail  ED WITH(NOLOCK)
                                 ON ed.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK)
                                 ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
                           INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
                                 ON EOAT.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
                           LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
                                 ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK)
                                 ON OAM.HiringStatusID = HSM.HiringStatusID
                           INNER JOIN MultipleSelection MS WITH(NOLOCK)
                                 ON MS.MultipleSelectionID=OAT.MultipleSelectionID
                           INNER JOIN Selection ss WITH(NOLOCK)
                                 ON ss.SelectionID=ms.SelectionID
                           INNER JOIN CandidateMaster CM WITH(NOLOCK)
                                 ON cm.CandidateID=Ss.CandidateID
                           LEFT JOIN CandidatePortal CP WITH(NOLOCK)
                                 ON CP.CandidateID = CM.CandidateID
                           LEFT JOIN RequirementMaster rm WITH(NOLOCK)
                                ON RM.RequirementID = ss.RequirementID
                           LEFT JOIN ClientMaster cl WITH(NOLOCK)
                                ON CL.ClientID = RM.ClientID
                           LEFT JOIN RequirementUserTxn rut WITH(NOLOCK)
                                 ON rut.RequirementID=ss.RequirementID
                           LEFT JOIN UserMaster um WITH(NOLOCK)
                                 on um.UserID=rut.AccountManager
							LEFT OUTER JOIN (
                                                SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
                                                RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
                                                FROM EmploymentEnd
                                                ) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID   AND destrank=1
							LEFT JOIN EmailToCandidateTxn ECTxn WITH(NOLOCK) ON ECTxn.CandidateID = CM.CandidateID
							LEFT JOIN EmailToCandidate ETC WITH(NOLOCK) ON  ETC.EmailToCandidateID = ECTxn.EmailToCandidateID
                           WHERE EPS.EmploymentProjectStatusMasterID  IN (1,10,11)
                                 AND HSM.HiringStatusID = 2
                                 AND (a.EmploymentExpectedEndDate > GETDATE()
                                        OR a.EmploymentExpectedEndDate is null)
                                 AND (ESD.SupervisorName is null or esd.SupervisorEmail is null
                                 or ed.WorkEmail is null or ed.WorkPhone is null)
                                 AND DATEDIFF(day,ee.EmploymentStartDate,GETDATE())>0
                                 AND CL.ClientAccountTypeID = 1 ----  ONLY FOR RCI CA
                                 AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
								 AND CL.ClientID NOT IN (110,196) -- Removed RCI Employees and  CLIENT NAME(The Hartford) 
								 AND EmailSentTypeID = 11
				)
				Select 
					Email
					,CandidateID
					,FirstName
					,DisplayUserName=isnull(DisplayUserName,'Hetal')
					,UserEmail=isnull(UserEmail,'hetal@rangam.com')
					,DayDiff
					,RequirementCode
					,ClientName
					--,CONCAT(SiteUrl,ActionName,dbo.UrlEncode([dbo].[Encrypt](EmploymentOATXNID,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))) Link 
					,CONCAT(SiteUrl,ActionName,dbo.UrlEncode([dbo].[AESEncrypt](EmploymentOATXNID))) Link
				INTO #tmp  
				FROM CTT

		

			IF (SELECT COUNT(0) FROM #tmp) > 1
				BEGIN
					SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +	
					'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ RequirementCode + '</td>' +
					'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ ClientName + '</td>' +			
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ FirstName + '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ Email + '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+ Link +'">' + 'Click Here' + '<a></td>' +
						'</tr>'
					FROM #tmp
			
					SET @tableHTML =
						N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
						N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Requirement Code</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Client Name</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Consultants</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Email</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Action</th> 
						</tr>' + @Table +	N'</table>'
				
					SELECT @tableHTML as html
				END
		
		DROP TABLE #tmp
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

