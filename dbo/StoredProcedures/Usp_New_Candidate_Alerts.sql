
CREATE PROCEDURE [dbo].[Usp_New_Candidate_Alerts]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 02/12/2016
-- Description: excute sp on every day 23:59:59 so send alert to AM for 
		-- newly entered candidate 
-- Parameters	:	Exec [Usp_New_Candidate_Alerts] 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		DECLARE @StartDate Datetime
		DECLARE @EndDate Datetime
		DECLARE @Email varchar(max)
		declare @body varchar(max)

		Set @StartDate=CAST(FLOOR(CAST(GETDATE() AS FLOAT)) AS DATETIME) 
		Set @EndDate=DATEADD(DAY, 1, CAST(FLOOR(CAST(GETDATE() AS FLOAT)) AS DATETIME))

		DECLARE @SiteURL VARCHAR(250) = ''
		Select @SiteURL = KeyValue FROM AppConfig with(NOLOCK) Where KeyText = 'SiteURL' and CompanyID = 1

		SELECT @Email=STUFF(( select distinct
			 ';' + fem.Email
		FROM CandidateMaster CM WITH(NOLOCK) 
			inner join CandidateContactTxn CCT WITH(NOLOCK) 
				on CCT.CandidateID=CM.CandidateID
			inner join vw_AddressDetail AD WITH(NOLOCK) 
				on Ad.AddressID=CCT.AddressID
			inner join UserAlerts UA WITH(NOLOCK) 
				on ua.StateID=ad.StateID
			inner join UserMaster UM on um.UserID=ua.UserID and um.IsActive=1
			inner join UserCompanyTxn UCT WITH(NOLOCK) 
				on uct.UserID=UM.UserID and uct.ClientAccountTypeID=1
			inner join FromEmailMaster FEM WITH(NOLOCK) 
				on fem.FromEmailID=uct.FromEmailID	 
		WHERE CM.CreatedDate BETWEEN 
		   @StartDate AND @EndDate
		   FOR XML PATH('')), 1, 1, '') 
				
		
 	
		set @body = CAST ( (
		SELECT td='<a href="'+ @SiteURL + '"/Candidate/Details/'+ cast( CandidateID  as varchar(30) )+ '" style="text-decoration: underline;" target="_blank">'
			+ FirstName + '</a>','',
		td = Email,'',
		td = Phone,'',
		td = Location ,'',
		td = case when RequirementID=0 then '--' else 
		 '<a href="'+ @SiteURL + '"/Requirement/Details/'+ cast( RequirementID  as varchar(30) )+ '" style="text-decoration: underline;" target="_blank">'
			+ RequirementCode + '</a>' end
		FROM (
      
		SELECT CM.CandidateID,FirstName,LastName,CM.Email,Phone=COALESCE(CM.Mobile,cm.home,cm.work,cm.fax)
		,Location=isnull(ad.CityName,'')+', '+isnull(Ad.StateShortName,'')+', '+isnull(ad.ZIPCode,'')
		,AD.StateID
		,RequirementID=isnull(RM.RequirementID,0)
		,RM.RequirementCode
		FROM CandidateMaster CM WITH(NOLOCK) 
			inner join CandidateContactTxn CCT WITH(NOLOCK) 
				on CCT.CandidateID=CM.CandidateID
			inner join vw_AddressDetail AD WITH(NOLOCK) 
				on Ad.AddressID=CCT.AddressID
			inner Join (select distinct StateID from UserAlerts)
				UA on ua.StateID=Ad.StateID
			left join Selection S WITH(NOLOCK) 
				on s.CandidateID=cm.CandidateID
				and s.SelectionDate BETWEEN			
					@StartDate AND @EndDate
			left join MultipleSelection Ms WITH(NOLOCK) 
				on ms.SelectionID=s.SelectionID and ms.ActionTaken=3			
				and ms.ActionTakenDate BETWEEN @StartDate AND @EndDate
			left join RequirementMaster RM WITH(NOLOCK) 
				on RM.RequirementID=case when ms.ActionTaken=3 then s.RequirementID ELSe 0 end		
		WHERE CM.CreatedDate BETWEEN 
		   @StartDate AND @EndDate  
			--AND AD.StateID=35
			  ) as d order by CandidateID
		FOR XML PATH('tr'), TYPE
		) AS VARCHAR(MAX) )

		Set @body=REPLACE(@body,'<td>','<td style="border-width: 1px; padding: 6px; border-style: solid; border-color: #dfdfdf;">')
		set @body = '<table style="font-size: 12px;color: #333333;width: 100%;border-width: 1px;border-color: #dfdfdf;border-collapse: collapse;" border="1">'
					  + '<tr  style="background-color: #C5C6C6; border-width: 1px; padding: 8px; border-style: solid; border-color: #dfdfdf; text-align: left;">'
					  + '<th>Candidate</th>'
					  + '<th>Email</th>'
					  + '<th>Phone</th>'
					  + '<th>Location</th>'
					  + '<th>Position Submitted</th>'
					  + '</tr>'
					  + replace( replace( @body, '&lt;', '<' ), '&gt;', '>' )
					  + '<table><div style="clear:both;"></div>'
 
		Declare @EmailBody varchar(max)
		select @EmailBody=EmailAlertText from EmailAlertsTemplate where EmailAlertType=2

		Set @EmailBody=REPLACE(@EmailBody,'#CandidateList#',@body)

		DECLARE @EmailNotificationToUserID INT=0
		IF(@Email is not null OR @Email<>'')
			BEGIN
				EXEC usp_IU_EmailNotificationToUser 
						@EmailTo=@Email,
						@EmailBCC =NULL,
						@EmailCC =NULL,
						@EmailSubject ='Alerts for New Candidate',
						@EmailBody =@EmailBody,
						@FromEmailID =1,
						@SenderUserID=55,--default auto generated user due to not allowed NULL
						@ID = @EmailNotificationToUserID OUTPUT
			END									  
	END TRY       
	BEGIN CATCH
			EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

