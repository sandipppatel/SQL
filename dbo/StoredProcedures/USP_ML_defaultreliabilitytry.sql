
/* 
Stored Procedure GetstudentnameInOutputVariable is modified to collect the
email address of the student with the help of the Alert Keyword
*/ 

CREATE PROCEDURE [USP_ML_defaultreliabilitytry]
(

@start_r datetime,
@end_r  datetime,  
@Jobtitletext varchar(50)
--Input parameter ,  Studentid of the student
--@studentname VARCHAR (200) OUT,    -- Output parameter to collect the student name
--@StudentEmail VARCHAR (200)OUT     -- Output Parameter to collect the student email
)
AS
BEGIN

     select um.DisplayUserName ,ua.UserActiveFromDate,ms.ActionTaken,ut.UserActiveToDate, Count(RAT.RequirementID) AS 'Total Requirement' from Selection S
    INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
    inner join Requirementmaster rm on s.RequirementID = rm.RequirementID
inner join RequirementAssignTxn AS RAT WITH (NOLOCK) ON rm.RequirementID = RAT.RequirementID
    inner join UserMaster um on RAT.UserID = um.UserID
    inner join UserActiveFrom ua on um.UserID = ua.UserID
    left join UserActiveTo ut on um.UserID = ut.UserID
	Left Join JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID = RM.JobTitleID
WHERE CAST(RM.CreatedDate AS DATE )  between CAST(@start_r AS DATE) and CAST(@end_r AS DATE)  
    AND um.IsActive = 1 
	--AND rm.JobTitleID = @jobtitle
	 AND RTRIM(LTRIM(JTM.JobTitleText)) LIKE RTRIM(LTRIM(@Jobtitletext))  
                                        
                                       
  Group By um.UserID,um.DisplayUserName,ua.UserActiveFromDate,ut.UserActiveToDate,ms.ActionTaken
    order by um.DisplayUserName ASC    
                             
END

GO

