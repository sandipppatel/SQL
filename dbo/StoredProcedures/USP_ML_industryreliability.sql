
/* 
Stored Procedure GetstudentnameInOutputVariable is modified to collect the
email address of the student with the help of the Alert Keyword
*/ 

CREATE PROCEDURE [USP_ML_industryreliability]
(

@start_r datetime,
@end_r  datetime, 
@category VARCHAR(50)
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
		c.CategoryName,
		ut.UserActiveToDate, 
		COUNT(RAT.RequirementID) AS 'Total Requirement' 
	FROM Selection S
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
		INNER JOIN Requirementmaster rm WITH (NOLOCK) ON s.RequirementID = rm.RequirementID
		INNER JOIN CategoryMaster c  WITH (NOLOCK) ON rm.CategoryID = c.CategoryID
		INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON rm.RequirementID = RAT.RequirementID
		INNER JOIN UserMaster um WITH (NOLOCK) ON RAT.UserID = um.UserID
		INNER JOIN UserActiveFrom ua WITH (NOLOCK) ON um.UserID = ua.UserID
		LEFT JOIN UserActiveTo ut WITH (NOLOCK) ON um.UserID = ut.UserID
	WHERE CAST(RM.CreatedDate AS DATE )  
		BETWEEN CAST(@start_r AS DATE) AND CAST(@end_r AS DATE) 
		AND um.IsActive = 1 
		AND um.DisplayUserName NOT IN ('Trainee') 
		AND c.CategoryName =  @category
	GROUP BY um.UserID,um.DisplayUserName,ua.UserActiveFromDate,c.CategoryName,ut.UserActiveToDate,ms.ActionTaken
    ORDER BY um.DisplayUserName ASC 
                             
END

GO

