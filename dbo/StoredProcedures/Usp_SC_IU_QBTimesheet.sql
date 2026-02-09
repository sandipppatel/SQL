CREATE PROCEDURE[Usp_SC_IU_QBTimesheet]  
 -- =============================================  
 -- Author  : Shailesh Desai
 -- Create date : 11-Feb-2025  
 -- Description : Insert or update QBTimesheet & QBTimesheetWorkedHours  
 -- Parameters : Exec [Usp_IU_QBTimesheet] 55,2191,9,'Update1',true,202,2,'02:00,01:00,02:00,10:00,08:00,00:00,01:50',2016,0  
   
 -- =============================================  
 @QBTimesheetID INT = 0  
 ,@EmploymentMasterID int = 0      
 ,@ClientID int = 0  
 ,@QBTWeekNo int = 0   
 ,@QBTYear int = 0  
 ,@IsDeleted bit = 0  
 ,@Userid int = 0  
 ,@IsApproved Bit = 0 
 ,@CompanyID int = 0
 ,@QBTimeSheetTVP QBTimesheetType READONLY  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT, @QBTDated varchar(500) = NULL  
    
  
  
   --DECLARE @StartDate DATE =DATEADD(wk, DATEDIFF(wk, 7, '1/1/' + convert(varchar(6),@QBTYear)) + (@QBTWeekNo-1), 7)  
   --  , @EndDate DATE =DATEADD(wk, DATEDIFF(wk, 5, '1/1/' + convert(varchar(6),@QBTYear)) + (@QBTWeekNo-1), 6)  
  
   --declare @tbl as table(ID int identity,  
   -- WeekDates datetime    
   -- )  
  
   --insert into @tbl(WeekDates)  
   --SELECT  DATEADD(DAY, nbr - 1, @StartDate) as CurrentWeekDates  
   --FROM    ( SELECT    ROW_NUMBER() OVER ( ORDER BY c.object_id ) AS Nbr  
   --    FROM      sys.columns c  
   --  ) nbrs  
   --WHERE   nbr - 1 <= DATEDIFF(DAY, @StartDate, @EndDate)  
  
   DECLARE @SNo INT= 0, @ENo INT= 6, @DayName VARCHAR(15)= '';  
  
   DECLARE @QBTYearP INT = 0   
   IF @QBTWeekNo = 53   
   BEGIN  
    SET @QBTYearP = @QBTYear - 1  
   END  
  
    SET @DayName =  
    (  
    SELECT DayName  
    FROM DBO.UDF_GetClientStartWeekDays(@ClientID)  
    WHERE ID = 1  
    );  
    IF 'Saturday' = @DayName  
    BEGIN  
        SELECT @SNo = @SNo - 2,  
       @ENo = @ENo - 2;  
    END;  
    ELSE  
    IF 'Sunday' = @DayName  -- @DayName  
    BEGIN  
        SELECT @SNo = @SNo - 1,  
       @ENo = @ENo - 1;  
    END;  
    ELSE  
    IF 'Monday' = @DayName  
    BEGIN  
        SELECT @SNo = @SNo,  
       @ENo = @ENo;  
    END;  
    ELSE  
    IF 'Tuesday' = @DayName  
    BEGIN  
        SELECT @SNo = @SNo + 1,  
       @ENo = @ENo + 1;  
    END;  
    ELSE  
    IF 'Wednesday' = @DayName  
    BEGIN  
        SELECT @SNo = @SNo + 2,  
       @ENo = @ENo + 2;  
    END;  
    ELSE  
    IF 'Thursday' = @DayName  
    BEGIN  
        SELECT @SNo = @SNo + 3,  
       @ENo = @ENo + 3;  
    END;  
    ELSE  
    IF 'Friday' = @DayName  
    BEGIN  
        SELECT @SNo = @SNo + 4,  
       @ENo = @ENo + 4;  
    END;;;;;;  
    DECLARE @StartDate DATE, @EndDate DATE;  
    WITH CTE  
     AS (SELECT DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, +STR(@QBTYear)+'-01-01')), @SNo) AS StartDate,  
        DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, STR(@QBTYear)+'-01-01')), @ENo) AS EndDate  
     FROM  
     (  
         SELECT DISTINCT  
        number  
         FROM master.dbo.spt_values  
         WHERE name IS NULL  
     ) n  
     WHERE DATEADD(wk, number, STR(@QBTYear)+'-01-01') <= STR(@QBTYear)+'-12-31')  
     SELECT @StartDate = StartDate,  
        @EndDate = EndDate  
     FROM CTE  
     WHERE --YEAR(StartDate) = @QBTYear OR YEAR(EndDate) = @QBTYear  
     ((@QBTYearP = 0 AND YEAR(StartDate) = @QBTYear   
     OR Year(EndDate) = @QBTYear)   
     OR (@QBTYearP <> 0   
     AND YEAR(StartDate) = @QBTYearP OR Year(EndDate) = @QBTYearP))  
       AND CAST(LTRIM(STR(CASE  
          WHEN 7-DATEPART(dw, DATEADD(dd, 1, DATEADD(yy, DATEDIFF(yy, 0, StartDate), 0))) < 2  
          THEN DATEPART(wk, StartDate)  
          ELSE DATEPART(wk, StartDate)  
          END)) AS INT) = @QBTWeekNo;  
    DECLARE @tbl AS TABLE  
    (ID INT, WeekDates DATETIME);  
    INSERT INTO @tbl(ID, WeekDates)  
       SELECT Datepart(WEEKDAY, DATEADD(DAY, nbr - 1, @StartDate)),  
       DATEADD(DAY, nbr - 1, @StartDate) AS CurrentWeekDates  
       FROM  
       (  
       SELECT ROW_NUMBER() OVER(ORDER BY c.object_id) AS Nbr  
       FROM sys.columns c  
       ) nbrs  
       WHERE nbr - 1 <= DATEDIFF(DAY, @StartDate, @EndDate);  
  
  IF (NOT EXISTS (  
      SELECT 1  
      FROM QBTimesheet WITH (NOLOCK)  
      WHERE QBTWeekNo = @QBTWeekNo and QBTYear = @QBTYear and [EmploymentMasterID] = @EmploymentMasterID  
      )  
     )  
   BEGIN  
    INSERT INTO [dbo].[QBTimesheet]  
         (  
         [EmploymentMasterID]           
         ,[ClientID]  
         ,[QBTWeekNo]  
         ,[QBTYear]  
         ,[CreatedBy]  
         ,[CreatedDate] 
		 ,[CompanyID]
         )  
      VALUES  
         (  
         @EmploymentMasterID           
         ,@ClientID    
         ,@QBTWeekNo  
         ,@QBTYear   
         ,@Userid  
         ,GETDATE() 
		 ,@CompanyID
         )  
  
    SET @ID = IDENT_CURRENT('QBTimesheet')  
   END  
  ELSE  
   BEGIN  
    UPDATE [dbo].[QBTimesheet]  
        SET [EmploymentMasterID] = @EmploymentMasterID         
        ,[ClientID] = @ClientID  
        ,[ModifiedBy] = @Userid  
        ,[ModifiedDate] = GETDATE()  
      WHERE  QBTWeekNo = @QBTWeekNo and QBTYear = @QBTYear and [EmploymentMasterID] = @EmploymentMasterID       
  
     SELECT @ID = QBTimesheetID FROM QBTimesheet WITH (NOLOCK)  
      WHERE QBTWeekNo = @QBTWeekNo and QBTYear = @QBTYear and [EmploymentMasterID] = @EmploymentMasterID  
  
      IF @IsApproved = 1  
      BEGIN  
       EXEC Usp_IU_QBTimesheetApproved 0,@ID,@IsApproved,@Userid  
      END  
   END    
  
   IF @ID <> 0 AND @ID IS NOT NULL --AND @QBTHoursWorked IS NOT NULL AND @QBTHoursWorked <> ''   
    BEGIN  
    --print 'Not Exits'  
      
    INSERT INTO [dbo].[QBTimesheetWorkedHours]  
           ([QBTimesheetID]  
         ,[QBTDated]  
         ,[QBTHoursWorked]  
         ,[QBTPayRollTypeID]  
         ,[QBTNotes]  
         ,[QBTIsBillable]  
         ,[IsDeleted]  
		 ,[CompanyID]
            )  
     SELECT @ID, WeekDates, QBHours,QBTPayRollTypeID,QBTNotes,QBTIsBillable,@IsDeleted,@CompanyID from @QBTimeSheetTVP tvp  
     INNER JOIN @tbl  tb on tb.ID = tvp.ID  
     WHERE Not Exists(select 1 from QBTimesheetWorkedHours QB WITH(NOLOCK) where QB. QBTimesheetID = @ID AND  IsDeleted = 0   
            and tvp.QBTPayRollTypeID  = QB.QBTPayRollTypeID  
            and CAST(TB.WeekDates AS DATE) = CAST(QB.QBTDated AS DATE)  
        )  
   --print 'exists'  
  
   UPDATE [dbo].[QBTimesheetWorkedHours]  
        SET QBTHoursWorked =   QBHours   
        , QBTNotes = tvp.QBTNotes  
        , QBTIsBillable =  tvp.QBTIsBillable  
        , IsDeleted = @IsDeleted       
        FROM QBTimesheetWorkedHours t  
         INNER JOIN @tbl  tb on tb.WeekDates = t.QBTDated  
         INNER JOIN @QBTimeSheetTVP tvp on tvp.ID=tb.ID                     
       Where t.QBTimesheetID = @ID AND CAST(t.QBTDated as DATE) = cast(tb.WeekDates as date)           
         AND  t.[QBTPayRollTypeID] = tvp.QBTPayRollTypeID  
         AND  t.IsDeleted = 0           
    END  
  SELECT @ID  
  SET NOCOUNT OFF  
  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

