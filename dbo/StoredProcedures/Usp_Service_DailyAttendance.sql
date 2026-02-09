
  
CREATE PROCEDURE [Usp_Service_DailyAttendance]  
--Author  : Haresh  
--Created ON. : 20/08/2015  
--Description : Daily Attendance  
--Parameter : Exec [dbo].[Usp_Service_DailyAttendance]  
--updated by Haresh : for user attendance by accountmanager wise  
AS  
     BEGIN  
         BEGIN TRY  
             --  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
             SET NOCOUNT ON;  
  
            
   select * INTO #tblAMWise  
    from (  
     SELECT UM.UserID  
      ,UM.DisplayUserName  
      ,ReportTO.ParentUserID AS ReportToPersonID  
      ,ReportTeamUser.DisplayUserName AS ReportToPerson  
      ,ReportTO.ParentUserID  
      ,ReportTeamUser.RoleID  
      ,AMName=CASE WHEN ReportTeamUser.RoleID in(2,5,11,12,28,30,33,34) THEN  
       ReportTeamUser.DisplayUserName  
       WHEN ReportTO.ParentUserID=93 THEN  
       ReportTeamUser.DisplayUserName  
      WHEN ReportTeamUser.RoleID NOT in(2,5,11,12,28,30,33,34) THEN  
       CASE WHEN ReportAMUser.RoleID in(2,5,11,12,28,30,33,34) THEN  
        ReportAMUser.DisplayUserName  
       ELSE  
        CASE WHEN ReportAMUser.RoleID NOT  in(2,5,11,12,28,30,33,34) THEN  
         CASE WHEN ReportParentAMUser.RoleID in(2,5,11,12,28,30,33,34) THEN  
          ReportParentAMUser.DisplayUserName  
         END  
        END  
       END  
      END  
      ,AMUserID=CASE WHEN ReportTeamUser.RoleID in(2,5,11,12,28,30,33,34) THEN  
       ReportTeamUser.UserID  
       WHEN ReportTO.ParentUserID=93 THEN  
       ReportTeamUser.UserID  
      WHEN ReportTeamUser.RoleID NOT in(2,5,11,12,28,30,33,34) THEN  
       CASE WHEN ReportAMUser.RoleID in(2,5,11,12,28,30,33,34) THEN  
        ReportAMUser.UserID  
       ELSE  
        CASE WHEN ReportAMUser.RoleID NOT  in(2,5,11,12,28,30,33,34) THEN  
         CASE WHEN ReportParentAMUser.RoleID in(2,5,11,12,28,30,33,34) THEN  
          ReportParentAMUser.UserID  
         END  
        END  
       END  
      END  
  
      FROM UserMaster UM WITH(NOLOCK)  
       LEFT JOIN UserReportAuthority ReportTO WITH(NOLOCK)  
        ON ReportTO.UserID=UM.UserID  
       LEFT JOIN UserMaster ReportTeamUser WITH(NOLOCK)   
        ON ReportTeamUser.UserID=  
         CASE WHEN ReportTO.ParentUserID=435 THEN 8   
         WHEN ReportTO.ParentUserID=2 THEN 12   
         ELSE ReportTO.ParentUserID END  
  
       LEFT JOIN UserReportAuthority ReportTeam WITH(NOLOCK)  
        ON ReportTeam.UserID=  
         CASE WHEN ReportTO.ParentUserID=435 THEN 8   
         WHEN ReportTO.ParentUserID=2 THEN 12   
         ELSE ReportTO.ParentUserID END   
  
       LEFT JOIN UserReportAuthority ReportAM WITH(NOLOCK)  
        ON ReportAM.UserID=CASE WHEN ReportTeam.ParentUserID=435 THEN 8   
          WHEN ReportTeam.ParentUserID=2 THEN 12   
         ELSE  
          ReportTeam.ParentUserID  
         END  
  
       LEFT JOIN UserMaster ReportAMUser WITH(NOLOCK)   
        ON ReportAMUser.UserID=ReportAM.UserID  
  
       LEFT JOIN UserReportAuthority ReportParentAM WITH(NOLOCK)  
        ON ReportParentAM.UserID=CASE WHEN ReportAM.ParentUserID=435 THEN 8   
          WHEN ReportAM.ParentUserID=2 THEN 12   
         ELSE   
          ReportAM.ParentUserID  
        END  
       LEFT JOIN UserMaster ReportParentAMUser WITH(NOLOCK)   
        ON ReportParentAMUser.UserID=ReportParentAM.UserID  
  
  
       WHERE UM.IsActive=1   
       AND UM.RoleID NOT IN(1,15,38,40)  
         
     )s  
     
           ; WITH tmp  
                  AS (SELECT  
                             SUM(DATEDIFF(MINUTE, OutTime, InTime)) AS TotalBreak,  
                             UserID,  
                             CONVERT( VARCHAR, OutTime, 12) AS OutTime  
                      FROM  
                           UserBreakTime WITH (NOLOCK)  
                      GROUP BY  
                               UserID,  
                               CONVERT( VARCHAR, OutTime, 12)),  
                  final  
                  AS (SELECT  
                             ROW_NUMBER() OVER(ORDER BY Lm.LocationName,  
                                                        ut.UserID,  
                                                        ut.InTime ASC) AS RecordNo,  
                             ut.userID,  
                             CONVERT(    VARCHAR(10), ut.InTime, 101) AS DateOnly,  
                             CONVERT(    VARCHAR(5), ut.InTime, 108)+' '+SUBSTRING(CONVERT(VARCHAR(19), ut.InTime, 100), 18, 2) AS InTimeOnly,  
                             CONVERT(    VARCHAR(5), ut.OutTime, 108)+' '+SUBSTRING(CONVERT(VARCHAR(19), ut.OutTime, 100), 18, 2) AS OutTimeOnly,  
                             RIGHT('0'+CAST(  
                             DATEDIFF(Minute, ut.InTime, ut.OutTime) / 60 AS      VARCHAR(10)), 2)+':'+RIGHT('0'+CAST(  
                             DATEDIFF(Minute, ut.InTime, ut.OutTime) % 60 AS VARCHAR(2)), 2) AS TotalHours,  
                             TotalBreak = CAST((  
                             tm.TotalBreak / 60) AS VARCHAR(8))+':'+RIGHT('0'+CAST((  
                             tm.TotalBreak % 60) AS VARCHAR(2)), 2),  
                             UM.DisplayUserName,  
                             Lm.LocationName OfficeLocation  
                      FROM  
                           UserAttendance ut WITH (NOLOCK)  
                           LEFT JOIN tmp tm   
        ON CONVERT( VARCHAR, UT.InTime, 12) = tm.OutTime AND tm.UserID = ut.UserID  
                           LEFT JOIN UserMaster UM WITH (NOLOCK)   
        ON ut.UserID = UM.UserID  
         LEFT JOIN LocationMaster LM WITH(NOLOCK)   
        ON LM.LocationID = UM.LocationID  
                      WHERE CONVERT(VARCHAR, ut.InTime, 12) >= ISNULL(CONVERT(VARCHAR(6), CONVERT(DATE, GETDATE()), 12), CONVERT(VARCHAR, UT.InTime, 12))  
                            AND CONVERT(VARCHAR, ut.InTime, 12) <= ISNULL(CONVERT(VARCHAR(6), CONVERT(DATE, GETDATE()), 12), CONVERT(VARCHAR, UT.InTime, 12))  
       AND RoleID NOT IN(1,15,38,40) -- Admin,Trainer,Super Admin,employer  
                           )  
       
                  SELECT  
                        ROW_NUMBER() OVER(PARTITION BY AMWise.AMUserID ORDER BY case when DateOnly is null then 1 else 0 end,AMWise.DisplayUserName ASC) AS RecordNo,  
                         AMWise.DisplayUserName,  
                         AMWise.UserID,  
       DateOnly,  
                         InTimeOnly,  
                         LM.LocationName as OfficeLocation,  
       AMWise.ReportToPerson,  
       AMWise.AMName,  
       AMWise.AMUserID,  
       IsPresent=case when DateOnly is null then 0 else 1 end  
        ,ISNULL((DATEDIFF(dd, (Select MAX(InTime) from UserAttendance Where UserAttendance.UserID = UM.UserID), Getdate())),0) As AbsentDays  
                 INTO #TblOrder FROM    
                       #tblAMWise  AMWise    
        Left JOIN  final ut   
       ON AMWise.UserID=UT.UserID  
      inner join usermaster um with(nolock)  
       on AMWise.UserID=um.UserID  
      LEFT JOIN LocationMaster LM on LM.LocationID=UM.LocationID  
      WHERE AMWise.AMuserID IS NOT NULL  
      AND um.isactive=1  
        
                  ORDER BY  
     AMUserID ASC  
  ;WITH CTE AS (
  select ROW_NUMBER() OVER(PARTITION BY UserID,DisplayUserName ORDER BY UserID ,DisplayUserName ASC) AS RecordNo,  
                        DisplayUserName,  
                         UserID,  
       DateOnly,  
                         InTimeOnly,  
                         OfficeLocation,  
       ReportToPerson,  
       AMName,  
       AMUserID,  
       IsPresent  
       ,AbsentDays  
   FROM #TblOrder      
   )
   SELECT ROW_NUMBER() OVER(PARTITION BY AMUserID ORDER BY absentdays ASC) AS RecordNo,  
                        DisplayUserName,  
                         UserID,  
       DateOnly,  
                         InTimeOnly,  
                         OfficeLocation,  
       ReportToPerson,  
       AMName,  
       AMUserID,  
       IsPresent  
       ,AbsentDays
FROM CTE
WHERE RecordNo =1
order by AMUserID,absentdays asc

          ;WITH tmpAM AS (SELECT DISTINCT AMUserID,AMName  
   FROM  #tblAMWise AM  
   ),  
   tmpOrders AS (  
   SELECT am.AMUserID  
   ,am.AMName  
   ,um.RoleID  
   ,CASE WHEN  USERID in(12) THEN   
    1  
    WHEN  USERID=8 THEN   
     2  
    WHEN  USERID=93 THEN   
     3  
    WHEN  RoleID=30 THEN   
     4  
    WHEN  RoleID=2 THEN   
     5  
    ELSE  
     6  
   END AS  Orders  
   FROM tmpam am inner join UserMaster uM WITH(NOLOCK) ON am.AMUserID=um.UserID where um.isactive=1  
   )  
   SELECT  * FROM tmpOrders ORDER BY  Orders,AMName  
   drop table #tblAMWise  
   DROP table #TblOrder  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

