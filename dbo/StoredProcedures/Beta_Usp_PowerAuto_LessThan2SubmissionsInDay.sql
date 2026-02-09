CREATE PROCEDURE [dbo].[Beta_Usp_PowerAuto_LessThan2SubmissionsInDay]  
-- =============================================  
-- Author : Sandip Patel  
-- Create date : 22Nov2023  
-- Description : Fetch Submission Within Hrs summary  
-- EXEC [dbo].[Beta_Usp_PowerAuto_LessThan2SubmissionsInDay] 1  
--==============================================  
--Change history   
--Sr no       Name               date              Changes                                  Reason   
 --==============================================  
--DECLARE  
 @CompanyID INT  = 1  
AS  
BEGIN  
 BEGIN TRY  
    
 IF OBJECT_ID('tempdb..#TempFetchedUsers') IS NULL
    BEGIN
        CREATE TABLE #TempFetchedUsers (
            UserID INT PRIMARY KEY,
            UserEmail varchar(150), 
            RecruiterName Varchar(150)
        );
    END
  If OBJECT_ID('tempdb..#RequirementDetail') IS NOT NULL  
  BEGIN  
   DROP TABLE #RequirementDetail;  
  END  
    INSERT INTO #TempFetchedUsers(UserID,UserEmail,RecruiterName)
    Select UM.UserID, UM.UserEmail, UM.DisplayUserName from UserMaster UM WITH(NOLOCK)
        INNER JOIN UserAttendance UA WITH(NOLOCK) ON UM.UserID = UA.UserID 
    Where UM.IsActive = 1 
        and UM.RoleID in (8,13,14,35,36,55 ) 
        and UM.UserID not in (1281)
        and CAST(UA.InTime as date) = CAST(Getdate()  AS date)


    SELECT NULL AccountManager  , 
        NULL SDM , 
        VW.RequirementID,   
        VW.ActionTakenDate as CreatedDate,  
        NULL RequirementAssignDate ,  
        T.UserID RecruiterID, T.RecruiterName,  
        CASE WHEN VW.ActionID IS NOT NULL THEN 1 ELSE 0 END  as TotalSubmission, 
        VW.ClientName, T.UserEmail  
    INTO dbo.#RequirementDetail  
    FROM #TempFetchedUsers T
        Left join VW_Submission VW WITH (NOLOCK) on t.UserID = vw.ActionTakenByUserID 
            AND VW.CompanyID = @CompanyID AND VW.ActionTaken=3     
            AND VW.ActionID >= 3 
            AND VW.SubmissionStatus = 2
        Where CAST(vw.ActionTakenDate AS date)  = CAST(Getdate()  AS date)


  Select  NULL AccountManager  , NULL SDM ,  t.RecruiterID,  
    RecruiterName, T.UserEmail, NULL RequirementID ,NULL RequirementCode,  
    NULL RequirementAssigned,  
     NULL CreatedDate, NULL RequirementAssignDate,  
     SUM(TotalSubmission) TotalSubmission, NULL ClientName  
  from dbo.#RequirementDetail T WITH (NOLOCK)  
  GROUP BY T.RecruiterID, T.UserEmail,   T.RecruiterName
  HAVING SUM(TotalSubmission) < 2

   
     
  
     
  If OBJECT_ID('tempdb..#RequirementDetail') IS NOT NULL  
  BEGIN  
   DROP TABLE #RequirementDetail;  
  END   
  If OBJECT_ID('tempdb..#TempFetchedUsers') IS NOT NULL  
  BEGIN  
   DROP TABLE #TempFetchedUsers;  
  END   
  
  
  
    
 END TRY  
 BEGIN CATCH   
    EXEC uspErrorHandling  
 END CATCH  
END

GO

