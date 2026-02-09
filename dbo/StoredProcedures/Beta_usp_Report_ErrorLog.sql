CREATE PROCEDURE [Beta_usp_Report_ErrorLog] 
--Author	: Haresh Kyada
--Created On: 03/19/2021
--Decription: Error log report

@PageNo INT = 1
,@PageSize INT = 20
,@StartDate DATETIME =   NULL ---'2017-06-05'
,@EndDate DATETIME =  NULL --- '2017-06-10'
AS
BEGIN
    BEGIN TRY
		
		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 10
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @PageSize

		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()-1))
			END

		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;
		
			
	SET @EndDate=DATEADD(ms, 86399997,@EndDate)

	;with tmp as ( 
		select 1 as Project,  ErrorID,ErrorDateTime as CreateDate,	ErrorMessage as Message,ErrorDescription,'WEB' as ServiceType,   
		''as ErrorLine ,''as UserName,''as HostName,'' as ErrorState,
		''as StackTrace,''as Origin,'' as LogLevel
		from errors WITH(NOLOCK)
		WHERE ErrorDateTime BETWEEN @StartDate AND @EndDate
		union
		select 2 as Project, ID as ErrorID,	Time_Stamp as CreateDate,Er_Message as Message	,Er_Procedure as ErrorDescription,	'Store Procedure' as ServiceType,Er_Line as ErrorLine ,UName as UserName,HName as HostName,Er_State as ErrorState,
		''as StackTrace,''as Origin,'' as LogLevel
		 from errorhandling WITH(NOLOCK)
		 WHERE Time_Stamp BETWEEN @StartDate AND @EndDate
		  union
		select 3 as Project, ErrorID, CreateDate,Message	,Exception as ErrorDescription,	ServiceType,''as ErrorLine ,''as UserName,''as HostName,'' as ErrorState,StackTrace,Origin,LogLevel 
		from errorservice WITH(NOLOCK)
		WHERE CreateDate BETWEEN @StartDate AND @EndDate
		)
		
		SELECT *
		,COUNT(ErrorID) OVER() TotalCount
		 FROM tmp
		ORDER BY Project ASC OFFSET @firstRecord Rows
		FETCH NEXT @pageSize Rows ONLY
		OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
END;

GO

