
CREATE PROCEDURE [USP_SC_Get_RecommendedJobList] 
-- =============================================
/*
Author		 :	Vishakha thorave
Created date :	25th April 2022
Description  :	Get candidate Profile
Parameter	 :	EXEC [USP_SC_Get_RecommendedJobList] 12
*/
-- =============================================
@CandidateID INT = 0
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;

			select JT.JobTitleText
			       ,JTM.JobTypeText
				   ,OTM.DisplayCaption RemoteOptionType
				   ,Rm.RequirementDuration
				   ,DM.DepartmentName
				   ,CM.ClientName
				   ,vw_Add.BaseAddress as Location
				   ,RM.CreatedDate 
            from CandidateRequirementActivityTxn T with (nolock)
            inner join RequirementMaster RM with (nolock)
			      on RM.RequirementID = T.RequirementID
			inner join JobTitleMaster JT with (nolock) 
			      on JT.JobTitleID = RM.JobTitleID
			inner join JobTypeMaster JTM with (nolock) 
			      on JTM.JobTypeID = RM.JobTypeID
			left join RemoteOptionTypeMaster OTM with (nolock) 
			      on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
			left join DepartmentMaster DM with (nolock) 
			      on DM.DepartmentID = RM.DepartmentID
			LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) 
			      ON CM.ClientID = RM.ClientID
			LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			      ON RL.RequirementID = rm.RequirementID
			LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			      ON RL.AddressID = AM.AddressID
			LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			      ON vw_add.AddressID=AM.AddressID
			 where T.CandidateID = @CandidateID
      END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
        END CATCH;
    END;

GO

