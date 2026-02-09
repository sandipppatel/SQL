


CREATE VIEW [dbo].[vw_ClientWiseResourcesDetail]
as
Select Year(GETTimeSheet.StartDate) as YR, GETTimeSheet.[ClientName], MontH(GETTimeSheet.StartDate) MNTH, COUNT(DISTINCT Email) AS Cnt, 
				  [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(GETTimeSheet.TotalHours, ':', '.')) AS INT))) TotalHours,
				  TRtmp.TRCnt,TRtmp.TRHours, JrTRtmp.JrTRCnt, JrTRtmp.JrTRHours, SrTRtmp.SrTRCnt, SrTRtmp.SrTRHours,
				  TLtmp.TLCnt, TLtmp.TLHours, ATLtmp.ATLCnt, ATLtmp.ATLHours,
				  ASDMtmp.ASDMCnt, ASDMtmp.ASDMHours,SDMtmp.SDMCnt, SDMtmp.SDMHours,
				  (SELECT Count(Distinct ISPUS.Email) FROM IntranetSPUserTimeSheet ISPUS WITH (NOLOCK)
						  INNER JOIN UserMaster UMst WITH (NOLOCK) On LTRIM(RTRIM(UMst.UserEmail))  = LTRIM(RTRIM(ISPUS.Email))
										  WHERE UMst.RoleID in (8,35,36,  13,14,  11,28)  and Year(ISPUS.StartDate) = Year(GETTimeSheet.StartDate) AND MONTH(ISPUS.StartDate) =  MontH(GETTimeSheet.StartDate) 
										  )  as MonthlyUniqueRes
				  FROM IntranetSPUserTimeSheet GETTimeSheet WITH (NOLOCK)
				  INNER JOIN UserMaster UM WITH (NOLOCK) On LTRIM(RTRIM(UM.UserEmail))  = LTRIM(RTRIM(GETTimeSheet.Email))
		  LEFT JOIN (
				  SELECT StartDate, ISP5.ClientName, COUNT(1) TRCnt,
				    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(ISP5.TotalHours, ':', '.')) AS INT))) TRHours
					    FROM IntranetSPUserTimeSheet ISP5 WITH (NOLOCK)
						  INNER JOIN UserMaster UM WITH (NOLOCK) On LTRIM(RTRIM(UM.UserEmail))  = LTRIM(RTRIM(ISP5.Email))
										  WHERE RoleID in (8) 
											   Group by StartDate, ISP5.ClientName 
				  )TRtmp on    (MONTH(TRtmp.StartDate) = Month(GETTimeSheet.StartDate)
											   AND  Year(TRtmp.StartDate) = Year(GETTimeSheet.StartDate))
											   AND TRtmp.ClientName = GETTimeSheet.ClientName
		  LEFT JOIN (
				  SELECT StartDate, ISP4.ClientName, COUNT(1) SrTRCnt,
				    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(ISP4.TotalHours, ':', '.')) AS INT))) SrTRHours
					    FROM IntranetSPUserTimeSheet ISP4 WITH (NOLOCK)
						  INNER JOIN UserMaster UM WITH (NOLOCK) On LTRIM(RTRIM(UM.UserEmail))  = LTRIM(RTRIM(ISP4.Email))
										  WHERE RoleID in (35) 
											   Group by StartDate, ISP4.ClientName 
				  )SrTRtmp on    (MONTH(SrTRtmp.StartDate) = Month(GETTimeSheet.StartDate)
											   AND  Year(SrTRtmp.StartDate) = Year(GETTimeSheet.StartDate))
											   AND SrTRtmp.ClientName = GETTimeSheet.ClientName
		  LEFT JOIN (
				  SELECT StartDate, ISP3.ClientName, COUNT(1) JrTRCnt,
				    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(ISP3.TotalHours, ':', '.')) AS INT))) JrTRHours
					    FROM IntranetSPUserTimeSheet ISP3 WITH (NOLOCK)
						  INNER JOIN UserMaster UM WITH (NOLOCK) On LTRIM(RTRIM(UM.UserEmail))  = LTRIM(RTRIM(ISP3.Email))
										  WHERE RoleID in (36) 
											   Group by StartDate, ISP3.ClientName 
				  )JrTRtmp on    (MONTH(JrTRtmp.StartDate) = Month(GETTimeSheet.StartDate)
											   AND  Year(JrTRtmp.StartDate) = Year(GETTimeSheet.StartDate))
											   AND JrTRtmp.ClientName = GETTimeSheet.ClientName
		  LEFT JOIN (
				  SELECT ISP22.StartDate, ISP22.ClientName, COUNT(1) ATLCnt,
				    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(ISP22.TotalHours, ':', '.')) AS INT))) ATLHours
					    FROM IntranetSPUserTimeSheet ISP22 WITH (NOLOCK)
						  INNER JOIN UserMaster UM3 WITH (NOLOCK) On LTRIM(RTRIM(UM3.UserEmail))  = LTRIM(RTRIM(ISP22.Email))
										  WHERE UM3.RoleID in (13) 
											   Group by ISP22.StartDate, ISP22.ClientName 
				  )ATLtmp on    (MONTH(ATLtmp.StartDate) = Month(GETTimeSheet.StartDate)
											   AND  Year(ATLtmp.StartDate) = Year(GETTimeSheet.StartDate))
											   AND ATLtmp.ClientName = GETTimeSheet.ClientName
		  LEFT JOIN (
				  SELECT ISP21.StartDate, ISP21.ClientName, COUNT(1) TLCnt,
				    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(ISP21.TotalHours, ':', '.')) AS INT))) TLHours
					    FROM IntranetSPUserTimeSheet ISP21 WITH (NOLOCK)
						  INNER JOIN UserMaster UM3 WITH (NOLOCK) On LTRIM(RTRIM(UM3.UserEmail))  = LTRIM(RTRIM(ISP21.Email))
										  WHERE UM3.RoleID in (14) 
											   Group by ISP21.StartDate, ISP21.ClientName 
				  )TLtmp on    (MONTH(TLtmp.StartDate) = Month(GETTimeSheet.StartDate)
											   AND  Year(TLtmp.StartDate) = Year(GETTimeSheet.StartDate))
											   AND TLtmp.ClientName = GETTimeSheet.ClientName

		  LEFT JOIN (
				  SELECT ISP1.StartDate, ISP1.ClientName, COUNT(1) ASDMCnt,
				    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(ISP1.TotalHours, ':', '.')) AS INT))) ASDMHours
					    FROM IntranetSPUserTimeSheet ISP1 WITH (NOLOCK)
						  INNER JOIN UserMaster UM1 WITH (NOLOCK) On LTRIM(RTRIM(UM1.UserEmail))  = LTRIM(RTRIM(ISP1.Email))
										  WHERE UM1.RoleID in (28) 
											   Group by ISP1.StartDate, ISP1.ClientName 
				  )ASDMtmp on    (MONTH(ASDMtmp.StartDate) = Month(GETTimeSheet.StartDate)
											   AND  Year(ASDMtmp.StartDate) = Year(GETTimeSheet.StartDate))
											   AND ASDMtmp.ClientName = GETTimeSheet.ClientName
		  LEFT JOIN (
				  SELECT ISP2.StartDate, ISP2.ClientName, COUNT(1) SDMCnt,
				    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(ISP2.TotalHours, ':', '.')) AS INT))) SDMHours
					    FROM IntranetSPUserTimeSheet ISP2 WITH (NOLOCK)
						  INNER JOIN UserMaster UM1 WITH (NOLOCK) On LTRIM(RTRIM(UM1.UserEmail))  = LTRIM(RTRIM(ISP2.Email))
										  WHERE UM1.RoleID in (11) 
											   Group by ISP2.StartDate, ISP2.ClientName 
				  )SDMtmp on    (MONTH(SDMtmp.StartDate) = Month(GETTimeSheet.StartDate)
											   AND  Year(SDMtmp.StartDate) = Year(GETTimeSheet.StartDate))
											   AND SDMtmp.ClientName = GETTimeSheet.ClientName
                        WHERE RoleID in (8,35,36,  13,14, 11,28) 
				    --AND Year(GETTimeSheet.StartDate) = YEAR(GETDATE()) 
				    --AND MONTH(GETTimeSheet.StartDAte) = 3 
				  GROUP BY GETTimeSheet.[ClientName], Year(GETTimeSheet.StartDate), MontH(GETTimeSheet.StartDate) 
				  ,TRtmp.TRCnt,TRtmp.TRHours, JrTRtmp.JrTRCnt, JrTRtmp.JrTRHours, SrTRtmp.SrTRCnt, SrTRtmp.SrTRHours,
				  TLtmp.TLCnt, TLtmp.TLHours, ATLtmp.ATLCnt, ATLtmp.ATLHours,
				  ASDMtmp.ASDMCnt, ASDMtmp.ASDMHours,SDMtmp.SDMCnt, SDMtmp.SDMHours
				  --Order by Year(GETTimeSheet.StartDate) desc, GETTimeSheet.ClientName asc 

GO

