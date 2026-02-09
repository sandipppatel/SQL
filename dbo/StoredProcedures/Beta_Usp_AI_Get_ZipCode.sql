CREATE PROCEDURE [dbo].[Beta_Usp_AI_Get_ZipCode]
--==============================================================
--Author		:	Sunil Jadhav
--Created Date	:	03-01-2025
--Description	: Get Zip code in its in DB based on State or city 
--Parameters	: Exec [Beta_Usp_AI_Get_ZipCode] 
--				   ,@CityName ='xyz'	
--				   ,@StateShortName ='AB'
--				   ,@CountryName  = 'India'

--==============================================================
--DECLARE 
      @CityName VARCHAR(100)=NULL
	  ,@StateName VARCHAR(500) = NULL
	 ,@StateShortName VARCHAR(3)=NULL
	 ,@CountryName VARCHAR(55) =NULL

AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
	DECLARE @CountryID INT = (SELECT CountryID From CountryMaster WITH (Nolock)  
	                          WHERE CountryName = @CountryName)

    DECLARE @StateID INT =(Select StateID from StateMaster WITH (NOLOCK)
                          WHERE @StateName=StateName AND StateShortName=@StateShortName AND CountryID=@CountryID)



IF @StateID IS NOT NULL or @StateID <>''
BEGIN 
             SELECT TOP 1 ZM.ZIPCode
             FROM dbo.ZIPCodeMaster AS ZM
             LEFT OUTER JOIN dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID
             LEFT OUTER JOIN dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID
             LEFT OUTER JOIN dbo.CountryMaster AS CM ON CM.CountryID = SM.CountryID
             WHERE  CITYM.CityName = @CityName
			   AND SM.StateID= @StateID
               AND CM.CountryID = @CountryID;
END 
ELSE   
BEGIN
     SELECT TOP 1 ZM.ZIPCode
             FROM dbo.ZIPCodeMaster AS ZM
             LEFT OUTER JOIN dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID
             LEFT OUTER JOIN dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID
             LEFT OUTER JOIN dbo.CountryMaster AS CM ON CM.CountryID = SM.CountryID
             WHERE  CITYM.CityName = @CityName
                  AND CM.CountryID = @CountryID;
END 
        SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling		
	END CATCH;
END

GO

