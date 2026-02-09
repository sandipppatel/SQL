CREATE PROCEDURE [Usp_Job_DailyAttendanceSummary]  
	----------------------------------------------------------
	--Author  : sandip patel  
	--Created ON. : 03/13/2025  
	--Description : Daily Attendance  
	--Parameter : Exec [dbo].[Usp_Job_DailyAttendanceSummary]  
	-----------------------------------------------------------
	/*
	Change History Log
	-----------------------------------------------------------
	Srno	Date		Updated by			Description.


	*/
	@CompanyID INT  = 1
	AS  
		 BEGIN  
			 BEGIN TRY  
				 --  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
				 SET NOCOUNT ON;  
    
						SELECT  
								 ROW_NUMBER() OVER(ORDER BY Lm.LocationName, ut.UserID, ut.InTime ASC) AS RecordNo,  
								 ut.userID,  
								 UM.DisplayUserName,  
								 Lm.LocationName OfficeLocation , 
								 CONVERT(    VARCHAR(10), ut.InTime, 101) AS DateOnly,  
								 CONVERT(    VARCHAR(5), ut.InTime, 108)+' '+SUBSTRING(CONVERT(VARCHAR(19), ut.InTime, 100), 18, 2) AS InTimeOnly,  
								 CONVERT(    VARCHAR(5), ut.OutTime, 108)+' '+SUBSTRING(CONVERT(VARCHAR(19), ut.OutTime, 100), 18, 2) AS OutTimeOnly,  
								 RIGHT('0'+CAST(  
								 DATEDIFF(Minute, ut.InTime, ut.OutTime) / 60 AS      VARCHAR(10)), 2)+':'+RIGHT('0'+CAST(  
								 DATEDIFF(Minute, ut.InTime, ut.OutTime) % 60 AS VARCHAR(2)), 2) AS TotalHours  
                            
						  FROM  
							   UserAttendance ut WITH (NOLOCK)  
							   LEFT JOIN UserMaster UM WITH (NOLOCK)   
										ON ut.UserID = UM.UserID  
								LEFT JOIN LocationMaster LM WITH(NOLOCK)   
											ON LM.LocationID = UM.LocationID  
						  WHERE CONVERT(date, ut.InTime) >=   CONVERT(DATE, GETDATE()-1)   
								AND CONVERT(date, ut.InTime) <=   CONVERT(DATE, GETDATE()-1)   
       
                          
				 SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

