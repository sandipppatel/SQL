
CREATE PROCEDURE [USP_SC_Get_SubmittedJobList] 
-- =============================================
/*
Author		 :	Vishakha thorave
Created date :	25th April 2022
Description  :	Get JobAlert Job List
Parameter	 :	EXEC [USP_SC_Get_SubmittedJobList] 1,10,12279

*/
-- =============================================
@PageNo INT= 1,
@PageSize INT= 10,
@CandidateID Int = 0
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
				DECLARE  @FirstRecord int	
	     	    SET @FirstRecord = (@PageNo - 1) * @PageSize;

		         select JT.JobTitleText
			          ,JTM.JobTypeText
				      ,OTM.DisplayCaption RemoteOptionType
				      ,Rm.RequirementDuration
				      ,Rm.RequirementID
				      ,DM.DepartmentName
				      ,CM.ClientName
				      ,vw_Add.BaseAddress as Location
				      ,RM.CreatedDate 
				      ,CM.ClientID
				      ,COUNT(0) OVER () AS TotalCount
				 from Selection S WITH(NOLOCK)
                 Inner join SingleSelection SS WITH(NOLOCK) 
				       on S.SelectionID = SS.SelectionID
                 Inner join MultipleSelection MS WITH(NOLOCK) 
				       on MS.SelectionID = SS.SelectionID
                 Inner join SubmissionTXN ST WITH(NOLOCK) 
				       on ms.MultipleSelectionID = st.MultipleSelectionID
                 Inner join SubmissionMaster SM WITH(NOLOCK) 
				       on SM.SubmissionID = ST.SubmissionID 
                 inner join  RequirementMaster RM with (nolock)
			           on S.RequirementID = RM.RequirementID
			     left join JobTitleMaster JT with (nolock) 
			           on JT.JobTitleID = RM.JobTitleID
			     left join JobTypeMaster JTM with (nolock) 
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
			     where CandidateID =@CandidateID and SM.SubmissionStatus = 2 and ms.ActionTaken = 3
			  	     order by rm.RequirementID 
			     Offset @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY 

    END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
        END CATCH;
    END;

GO

