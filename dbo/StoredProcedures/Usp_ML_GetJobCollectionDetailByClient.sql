

CREATE PROCEDURE[dbo].[Usp_ML_GetJobCollectionDetailByClient]

/*
Author		: Sandip Patel
Created On	: 21/Apr/2021
Description	: Get job details by Client 
Parameters	: 
		 
*/ 
@ClientID INT = 0 ,
@SourceID	INT  = 1 ----- 1 = Direct Employer , 2 = SourcePros 
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            if @SourceID = 1 
			BEGIN
			Select jc.jobCollectionID , Jc.jobTitle, jc.JobDescription, JC.Zipcode 
			from  JobCollection jc WITH(NOLOCK)
			 where  client IN (Select Company from [dbo].[JobScrapingCompany] where JobScrapingCompanyID
				= @ClientID)
			END 
			ELSE IF @sourceid = 2
				BEGIN
					--Select jc.RequirementID jobCollectionID , JTM.[JobTitleText] as jobTitle, jc.[RequirementJobDescription] as JobDescription, ad.Zipcode 
					--from  TalentArbor.Dbo.RequirementMaster jc WITH(NOLOCK)
					--	INNER JOIN TalentArbor.Dbo.JobTitleMaster JTM WITH(NOLOCK) on JTM.JobtitleID = JC.JobtitleID
					--	INNER JOIN SourcePros.[dbo].[RequirementLocation] RL WITH(NOLOCK) on RL.RequirementID = JC.RequirementID
					--	INNER JOIN SourcePros.[dbo].[Beta_vw_AddressDetail] ad WITH(NOLOCK) on ad.AddressID = rl.AddressID

					--where  clientID = @ClientID


					Select RM.RequirementID jobCollectionID , JT.[JobTitleText] as jobTitle, RM.[RequirementJobDescription] as JobDescription, am.Zipcode 
					
                      FROM TalentArbor.Dbo.[RequirementMaster] RM WITH (NOLOCK)
                          INNER JOIN TalentArbor.Dbo.JobTitleMaster JT WITH (NOLOCK) ON RM.JobtitleID = JT.JobTitleID
                          INNER JOIN TalentArbor.Dbo.[ClientMaster] CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID
                          LEFT JOIN  TalentArbor.Dbo.[RequirementIndicator] RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID
                          LEFT JOIN TalentArbor.Dbo.[RequirementLocation] AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                          LEFT JOIN TalentArbor.Dbo.[Beta_vw_AddressDetail] AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                     WHERE EXISTS (Select 1 from TalentArbor.Dbo.RequirementStatusTxn RST WITH (NOLOCK) where RM.RequirementID = RST.RequirementID  and RST.Statusid  in (1,11))
					 AND RM.ClientID = @ClientID


				END

			 
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

