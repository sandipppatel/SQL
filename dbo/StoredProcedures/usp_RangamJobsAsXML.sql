-- =============================================
-- Author:		Nehal
-- Create date: 3rd Dec 2015
-- Description:	Open jobs for GlassDoor client
--				EXEC usp_RangamJobsAsXML
-- =============================================
CREATE PROCEDURE [usp_RangamJobsAsXML] 
	-- Add the parameters for the stored procedure here	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		-- SELECT statements for procedure here
		SELECT RM.RequirementID
			,RM.RequirementCode AS "JobCode"
			,URL='https://career.rangam.com/Home/Details/'+ Convert(varchar,RM.RequirementID) 
			,JTM.JobTitleText As Title
			,isnull((select ISNULL(am.Address1+',','') + ISNULL(cm.CityName +',','') +isnull(sm.StateShortName+',','')+isnull(zm.ZIPCode,'') as 'Joblocation'
								 from RequirementLocation RL with (nolock)
									inner join AddressMaster am with (nolock) on am.AddressID=RL.AddressID
									inner join ZIPCodeMaster zm with (nolock) on zm.ZIPCodeID=am.ZIPCodeID
									inner join CityMaster cm with (nolock) on cm.CityID=zm.CityID
									inner join StateMaster sm with (nolock) on sm.StateID=cm.StateID
								where RL.RequirementID=RM.RequirementID
							for xml PATH(''), type
						   ),'')
			,RM.RequirementDuration As Duration
			,RM.RequirementJobDescription As Description			
		FROM RequirementMaster RM WITH (NOLOCK)

			LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID			
			INNER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID
		WHERE RST.StatusID = 1 -- For Open Requirement Only
			AND CLM.IsDisplayCareerPage = 1
		FOR XML PATH('Job'), ROOT('Jobs')
	END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

