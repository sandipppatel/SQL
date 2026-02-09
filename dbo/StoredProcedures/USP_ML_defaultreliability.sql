
/* 
Stored Procedure GetstudentnameInOutputVariable is modified to collect the
email address of the student with the help of the Alert Keyword
*/ 

CREATE PROCEDURE [USP_ML_defaultreliability]
(

@start_r datetime,
@end_r  datetime,  
@jobtitle int
--Input parameter ,  Studentid of the student
--@studentname VARCHAR (200) OUT,    -- Output parameter to collect the student name
--@StudentEmail VARCHAR (200)OUT     -- Output Parameter to collect the student email
)
AS
BEGIN

    SELECT 
		um.DisplayUserName,
		ua.UserActiveFromDate,
		ms.ActionTaken,
		ut.UserActiveToDate, 
		Count(RAT.RequirementID) AS 'Total Requirement' 
	FROM Selection S
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
		INNER JOIN Requirementmaster rm ON s.RequirementID = rm.RequirementID
		INNER JOIN RequirementAssignTxn AS RAT WITH (NOLOCK) ON rm.RequirementID = RAT.RequirementID
		INNER JOIN UserMaster um ON RAT.UserID = um.UserID
		INNER JOIN UserActiveFrom ua ON um.UserID = ua.UserID
		LEFT JOIN UserActiveTo ut ON um.UserID = ut.UserID
	WHERE CAST(RM.CreatedDate AS DATE )  
		BETWEEN CAST(@start_r AS DATE) AND CAST(@end_r AS DATE)  
		AND um.IsActive = 1 
		AND rm.JobTitleID = @jobtitle
    GROUP BY um.UserID,um.DisplayUserName,ua.UserActiveFromDate,ut.UserActiveToDate,ms.ActionTaken
    ORDER BY um.DisplayUserName ASC    
                             
END

GO

