
CREATE VIEW [dbo].[VW_UserInOutLog]
/*
 Change History
 SrNo.		Updated Date		Updated By			Desc
 1			05-July-2023		Sandip Patel.		Resolved with addition the Year Filter
*/
	   AS

	  WITH UserCalendar AS 
	   (
			SELECT C.CDate,
				UM.UserID
			FROM Calendar C WITH (NOLOCK)
				CROSS APPLY UserMaster UM WITH (NOLOCK)
			WHERE UM.IsActive = 1 AND Roleid not in (1,16, 18, 19, 20, 38)
			and Year(c.CDate) = Year(getdate())  
	   )
 
		   SELECT --ROW_NUMBER() OVER(ORDER BY UC.UserID,ut.InTime ASC) AS RecordNo,
              
				    UC.UserID, 
				    UM.DisplayUserName,
				    CONVERT( VARCHAR(10), UC.CDate, 101) AS DateOnly,
				    --ISNULL(CONVERT( VARCHAR(5), ut.InTime, 108)+' '+SUBSTRING(CONVERT(VARCHAR(19), ut.InTime, 100), 18, 2),'00:00 AM') 
				    ut.InTime	AS InTime,
					--ISNULL(CONVERT( VARCHAR(5), ut.OutTime, 108)+' '+SUBSTRING(CONVERT(VARCHAR(19), ut.OutTime, 100), 18, 2),'00:00 AM') 
				    CASE WHEN InTime is not null and OutTime is null THEN DATEADD(MINUTE, 570, InTime) ELSE
				    ut.OutTime END AS OutTime,
				    --ISNULL(RIGHT('0'+CAST(DATEDIFF(Minute, ut.InTime, ut.OutTime) / 60 AS   VARCHAR(10)), 2)+':'+RIGHT('0'+CAST(DATEDIFF(Minute, ut.InTime, ut.OutTime) % 60 AS VARCHAR(2)), 2),'00:00') 
				    CASE WHEN InTime is not null and OutTime is null THEN '09.30' ELSE
				    ISNULL(Replace([dbo].[CountHourMinute] ( DATEDIFF(Minute, ut.InTime, ut.OutTime)),':','.'),'0.0') END
				    AS TotalHours,
				    DATEDIFF(Minute, ut.InTime, ut.OutTime)  AS TotalMins
                 
				    ,ISNULL((
					   SELECT 
						  Replace([dbo].[CountHourMinute] (SUM(DATEDIFF(MINUTE, OutTime, InTime))),':','.') AS TotalBreak
					   FROM UserBreakTime UBT WITH (NOLOCK)  
							 Where UM.UserID = UBT.UserID 
							 AND Year(UBT.InTime)  = Year(getdate()) 
							 AND CAST( UBT.InTime as date) =  CAST(ut.InTime as DATE)
				    ),'0.0') AS TotalBreak
				    ,(Select Count(DISTINCT UC.Userid) FROM UserCalendar UC) TotalResources
				    ,UT.Userid  AS PresenceResourcesID
			  FROM UserCalendar UC
				Inner JOIN UserMaster UM WITH(NOLOCK) ON UC.UserID = UM.UserID
				LEFT JOIN UserAttendance ut WITH (NOLOCK) ON ut.UserID = UM.UserID 
				AND Year(ut.InTime)  = Year(getdate())  AND  UC.UserID = ut.UserID 
				AND CAST(ut.InTime AS DATE) = CAST(UC.CDate as DATE)
			   WHERE UM.IsActive = 1 
			   and CAST(ut.InTime AS DATE) > = CAST('2024-01-01' as date) 
			    --AND UM.UserID = 1501

GO

