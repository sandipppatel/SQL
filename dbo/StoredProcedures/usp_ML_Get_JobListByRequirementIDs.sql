CREATE PROCEDURE [usp_ML_Get_JobListByRequirementIDs]
-- =============================================
-- Author: Sandip Patel
-- Create date: 08/02/2019
-- Description: Get filtered Requirements
-- =============================================
@RequiremenID varchar(150) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         BEGIN TRY
             SET NOCOUNT ON;
             
               Select RM.RequirementID, 
				    JTM.JobTitleText as JobTitle, 
				    SourceAbled.dbo.usp_ClearHTMLTags(RM.RequirementJobDescription) AS JobDescription,
				    CM.ClientName, 
				    AD.Address1 as Location,  
				    AD.CityName as City
		    from SourceAbled.dbo.RequirementMaster RM WITH(NOLOCK)
			 INNER JOIN SourceAbled.dbo.ClientMaster CM WITH(NOLOCK) ON RM.ClientID = CM.ClientID
			 LEFT JOIN SourceAbled.dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
			 LEFT JOIN SourceAbled.dbo.RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
			 LEFT JOIN SourceAbled.dbo.vw_AddressDetail AD WITH(NOLOCK) ON AD.AddressID = RL.AddressID
		   Where RM.RequirementID in (Select DATA from SourceAbled.[dbo].[Split](@RequiremenID,','))


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

