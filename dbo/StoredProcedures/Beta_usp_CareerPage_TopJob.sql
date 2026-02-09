

CREATE PROCEDURE [Beta_usp_CareerPage_TopJob] 
/*
	Author		:	Haresh 
	Created date:	05-Nov-2015
	Description	:	List Of open requirement to display in career.rangam.com Top job
 	
*/
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		declare @body varchar(max)
 
--    Create the body
set @body = cast( (
--select td = '<a href="http://career.rangam.com/jobs/details/'+ cast( RequirementID  as varchar(30) )+'/'+RequirementCode + '" style="text-decoration: underline;" target="_blank">'
--+ RequirementCode +'</a></td><td>' +
--JobTitleText + '</td><td>' + isnull(RequirementAddress,'--')


-------------   Updated By Sandip patel on live SourcePros DB 24-05-2016 for on Career page remove the RequirementCode 

select td = '<a href="http://career.rangam.com/jobs/details/'+ cast( RequirementID  as varchar(30) )+'/'+RequirementCode + '" style="text-decoration: underline;" target="_blank">'
 + JobTitleText + '</a></td><td>' + isnull(RequirementAddress,'--')
FROM (
      SELECT TOP 5
RM.RequirementID
,RM.RequirementCode
,coalesce(CM.CityName+',', '')+ coalesce(SM.StateShortName+',', '') + isnull(ZCM.ZIPCode, '') AS RequirementAddress
,JT.JobTitleText
,RD.CreatedDate
from requirementmaster RM WITH (NOLOCK)
		LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
		LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
		LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
		LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
		LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
		LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
		Left Outer Join RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID  
		INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID  
		Left Outer Join RequirementRate RR WITH(NOLOCK) ON RR.RequirementID = RM.RequirementID  	
	where ((rd.CreatedDate
	between DATEADD(DAY,-7,GETDATE()) AND GETDATE()) )
 
	
	and RST.StatusId IN (1,6) -- Req OPEN and/or OPEN/SLOT OVER - Added by Nehal T - 05/11/2017 
	order by RR.BillRateFromClient desc

      ) as d
for xml path( 'tr' ), type ) as varchar(max) )
 

 
-------------   Updated By Sandip patel on live SourcePros DB 24-05-2016 for on Career page remove the RequirementCode 
 
--set @body = '<table style="width: 100%;"  class="topjobtable">'
--              + '<tr><th>Job Code</th><th>Job Title</th><th>Location</th></tr>'
--              + replace( replace( @body, '&lt;', '<' ), '&gt;', '>' )
--              + '<table><div style="clear:both;"></div>'
set @body = '<table style="width: 100%;"  class="topjobtable">'
              + '<tr><th>Job Title</th><th>Location</th></tr>'
              + replace( replace( @body, '&lt;', '<' ), '&gt;', '>' )
              + '<table><div style="clear:both;"></div>'
 
 
select @body as TopsJob
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

