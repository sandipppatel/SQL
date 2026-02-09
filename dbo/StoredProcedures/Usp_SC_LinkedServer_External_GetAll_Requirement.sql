
CREATE PROCEDURE [Usp_SC_LinkedServer_External_GetAll_Requirement]  
  
/*  
 Author   : Haresh   
 Created date : 23 NOV 2023  
 Description  : List Of open requirement to display in TalentArbor job seeker search requirement  
 Parameters  : EXEC  [dbo].[Usp_SC_LinkedServer_External_GetAll_Requirement]  
	 @Keywords = null,  
     @CityIDs = null,  
     @StateIDs = null,  
     @CountryName=N'United States',  
     @ZipCodeIds = null,  
     @ZipCode = NULL,  
     @Miles = 0,  
     @CategoryID = NULL,  
     @RemoteOptionTypeID=null,  
     @JobTypes = NULL,  
     @LinkID =NULL,      
     @CompanyID =0,
	 @ClientID=0
     
 */  
@Keywords NVARCHAR(500) = '""',  
@CityIDs VARCHAR(2000) = NULL,  
@StateIDs VARCHAR(2000) = NULL,  
@CountryName VARCHAR(150) =NULL,  
@ZipCodeIds AS NVARCHAR(2000) = NULL,  
@ZipCode CHAR(11) = NULL,  
@Miles INT = 0,  
@CategoryID VARCHAR(200) = 0,  
@RemoteOptionTypeID VARCHAR(200) = NULL,  
@JobTypes VARCHAR(25) = NULL,  
@LinkID VARCHAR(36) = NULL,  
@CompanyID INT = 0,
@ClientID INT=0
AS  
BEGIN  
BEGIN TRY  
	SET NOCOUNT ON;  
	  
	DECLARE @FirstRec INT  
	DECLARE @CandidateID INT=0
	
	
	
	

	DECLARE @Min INT=0
	DECLARE @Max INT=0

	SELECT @Min=MIN(LinkedserverID),@Max=MAX(LinkedserverID) FROM LinkedServerMaster WITH(NOLOCK)
	


	CREATE TABLE #BasicTemp(RequirementID INT
		,RequirementCode	VARCHAR(150)
		,RemoteOptionTypeID	INT
		,RemoteOptionTypeName VARCHAR(100)	
		,JobTitleText VARCHAR(200)		
		,CreatedDate DATETIME
		,RequirementOpenDate DATETIME	
		,RequirementDuration VARCHAR(150)	
		,RequirementCloseTentativeDate DATETIME	
		,RequirementJobDescriptionText	VARCHAR(350)	
		,SelectionID INT	
		,RequirementAddress VARCHAR(500)			
		,StatusName	VARCHAR(150)	
		,CategoryName VARCHAR(150)		
		,JobPostDuration VARCHAR(100)		
		,ShareUrl	 VARCHAR(150)	
		,ClientID	INT
		,TalentChannelID	INT
		,CandidateRequirementActivityTxnID	INT
		,ViewDate	DATETIME
		,JobTypeText	VARCHAR(150)	
		,DepartmentName VARCHAR(250)
		,CountryShortName	 VARCHAR(250)
		,StateShortName	VARCHAR(250)
		,CityName VARCHAR(250)
	);  
  

	WHILE (@Min<=@Max)
		BEGIN
			
			DECLARE @LinkedServerName VARCHAR(100)
				,@DatabaseName VARCHAR(100)
				,@IsLinkedServer BIT=0
				,@IsActive BIT=0
				,@IsLinked BIT=0
			DECLARE @SqlQueryCan NVARCHAR(MAX)=''
			SELECT  @LinkedServerName=LinkedServerName
				,@DatabaseName=DatabaseName
				,@IsLinkedServer=IsLinkedServer
				,@IsActive=IsActive
			FROM LinkedServerMaster WITH(NOLOCK)
			WHERE LinkedServerID=@Min 				
			DECLARE @query NVARCHAR(MAX);
		
			DECLARE @Result INT=0	
			DECLARE @StoredProcedureName VARCHAR(150)='Usp_SC_LinkedServer_GetAll_Requirement'
			
			IF(@IsActive=1)
				BEGIN
					DECLARE @SqlQuery NVARCHAR(MAX) = 'IF EXISTS (
								SELECT 1
								FROM [' + @LinkedServerName + '].['+@DatabaseName+'].sys.procedures
								WHERE name = ''' + @StoredProcedureName + '''
							)
							SET @Result = 1
							ELSE
							SET @Result = 0'	
						-- Execute the dynamic query using sp_executesql
						EXEC sp_executesql @SqlQuery, N'@Result INT OUTPUT', @Result OUTPUT

					IF(@IsLinkedServer=1 AND @Result=1)
						BEGIN
							IF EXISTS (SELECT 1 FROM sys.servers WHERE name = @LinkedServerName AND is_linked = 1)
								BEGIN
									SET @IsLinked=1
								END	
						
							IF(@IsLinked=1)
								BEGIN

									SET @SqlQueryCan = '
										SELECT @CandidateID=CandidateID
										FROM [' + @LinkedServerName + '].['+@DatabaseName+'].dbo.CandidateMaster
										WHERE LinkID = ''' + @LinkID + ''''
												
									-- Execute the dynamic query using sp_executesql
									EXEC sp_executesql @SqlQueryCan, N'@CandidateID INT OUTPUT', @CandidateID OUTPUT
									
									SET @query = '
										EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.Usp_SC_LinkedServer_GetAll_Requirement 
											 @Keywords = ' + ISNULL('N''' + @Keywords + '''', 'NULL')+',
											 @CityIDs = ' + ISNULL('N''' + @CityIDs + '''', 'NULL')+',
											 @StateIDs =' + ISNULL('N''' + @StateIDs + '''', 'NULL')+',
											 @CountryName =' + ISNULL('N''' + @CountryName + '''', 'NULL')+',
											 @ZipCodeIds = ' + ISNULL('N''' + @ZipCodeIds + '''', 'NULL')+',
											 @ZipCode = ' + ISNULL('N''' + @ZipCode + '''', 'NULL')+',
											 @Miles = '+CAST(@Miles AS NVARCHAR(20))+',
											 @CategoryID = ' + ISNULL('N''' + @CategoryID + '''', 'NULL')+',
											 @RemoteOptionTypeID = ' + ISNULL('N''' + @RemoteOptionTypeID + '''', 'NULL')+',
											 @JobTypes =' + ISNULL('N''' + @JobTypes + '''', 'NULL')+',
											 @CandidateID = '+ CAST(@CandidateID AS NVARCHAR(20))+',
											 @CompanyID = '+ CAST(@CompanyID AS NVARCHAR(20))+',
											 @ClientID = '+ CAST(@ClientID AS NVARCHAR(20))

									Print @query
									INSERT INTO #BasicTemp(RequirementID
										,RequirementCode	
										,RemoteOptionTypeID	
										,RemoteOptionTypeName	
										,JobTitleText	
										,CreatedDate	
										,RequirementOpenDate	
										,RequirementDuration	
										,RequirementCloseTentativeDate	
										,RequirementJobDescriptionText	
										,SelectionID	
										,RequirementAddress	
										,StatusName	
										,CategoryName	
										,JobPostDuration	
										,ShareUrl	
										,ClientID	
										,TalentChannelID	
										,CandidateRequirementActivityTxnID	
										,ViewDate	
										,JobTypeText	
										,DepartmentName
										,CountryShortName	
										 ,StateShortName	
										  ,CityName)
									EXEC sp_executesql @query;
								END
						END
					ELSE
						BEGIN
							
							IF(@Result=1)
								BEGIN
									
									SET @SqlQueryCan = '
										SELECT @CandidateID=CandidateID
										FROM [' + @LinkedServerName + '].['+@DatabaseName+'].dbo.CandidateMaster
										WHERE LinkID = ''' + @LinkID + ''''
									EXEC sp_executesql @SqlQueryCan, N'@CandidateID INT OUTPUT', @CandidateID OUTPUT			
									SET @query = '
										EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.Usp_SC_LinkedServer_GetAll_Requirement 
											 @Keywords = ' + ISNULL('N''' + @Keywords + '''', 'NULL')+',
											 @CityIDs = ' + ISNULL('N''' + @CityIDs + '''', 'NULL')+',
											 @StateIDs =' + ISNULL('N''' + @StateIDs + '''', 'NULL')+',
											 @CountryName =' + ISNULL('N''' + @CountryName + '''', 'NULL')+',
											 @ZipCodeIds = ' + ISNULL('N''' + @ZipCodeIds + '''', 'NULL')+',
											 @ZipCode = ' + ISNULL('N''' + @ZipCode + '''', 'NULL')+',
											 @Miles = '+CAST(@Miles AS NVARCHAR(20))+',
											 @CategoryID = ' + ISNULL('N''' + @CategoryID + '''', 'NULL')+',
											 @RemoteOptionTypeID = ' + ISNULL('N''' + @RemoteOptionTypeID + '''', 'NULL')+',
											 @JobTypes =' + ISNULL('N''' + @JobTypes + '''', 'NULL')+',
											 @CandidateID = '+ CAST(@CandidateID AS NVARCHAR(20))+',
											 @CompanyID = '+ CAST(@CompanyID AS NVARCHAR(20))+',
											 @ClientID = '+ CAST(@ClientID AS NVARCHAR(20))
									Print @query
									INSERT INTO #BasicTemp(RequirementID
										,RequirementCode	
										,RemoteOptionTypeID	
										,RemoteOptionTypeName	
										,JobTitleText	
										,CreatedDate	
										,RequirementOpenDate	
										,RequirementDuration	
										,RequirementCloseTentativeDate	
										,RequirementJobDescriptionText	
										,SelectionID	
										,RequirementAddress	
										,StatusName	
										,CategoryName	
										,JobPostDuration	
										,ShareUrl	
										,ClientID	
										,TalentChannelID	
										,CandidateRequirementActivityTxnID	
										,ViewDate	
										,JobTypeText	
										,DepartmentName
										,CountryShortName	
										 ,StateShortName	
										  ,CityName)
									EXEC sp_executesql @query;
								END
						END
				END

			SET @Min=@Min+1
		END
		SELECT * from #BasicTemp
		ORDER BY CreatedDate DESC  
		
		DROP Table #BasicTemp

END TRY  
BEGIN CATCH  
	EXEC dbo.uspErrorHandling;  
END CATCH;  
END;

GO

