
CREATE PROCEDURE [Beta_usp_I_ImportRequirement]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 27/MAY/2019
	-- Description	: Import Requirement string for used in Import req API 
	-- Parameters	: Exec [Beta_usp_I_ImportRequirement]	
	-- =============================================
@ActualRequirement VARCHAR(MAX)=NULL
,@ClientID INT=0
AS
BEGIN
	BEGIN TRY
	DECLARE @ID INT=0
	DECLARE @Portal VARCHAR(50)=NULL
	DECLARE @JobCode VARCHAR(20)=NULL
	--beeline
	IF @ClientID in (115,87,212,249)
		BEGIN
			SET @Portal='Sanofi'
		END
	ELSE IF @ClientID in (5,23,31,105,106,149,153,166,172,196,227,235)
		BEGIN
			SET @Portal='beeline'
		END
	ELSE IF @ClientID in (3,22,26,39,146,147,148,159,173,178,190,191,209,216,217,218,219,224,225,236,239,242,248,203,224,257,262)
		BEGIN
			SET @Portal='filedglass'
		END
	ELSE IF @ClientID in (87,115,212)
		BEGIN
			SET @Portal='wand'
		END
	ELSE IF @ClientID in (2,6,20,21,29,54,86,138,156,162,184,200,201,230,234)
		BEGIN
			SET @Portal='other'
		END
	SELECT @JobCode=ShortName FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID
	IF (@ClientID>0 
		AND @ActualRequirement IS NOT NULL 
		AND @Portal IS NOT NULL)
		BEGIN
			INSERT INTO [dbo].ImportRequirement(
				ActualRequirement
				,ClientID
				,Portal
				,JobCode
				)
			VALUES(
				@ActualRequirement
				,@ClientID
				,@Portal
				,@JobCode
				)
				SET @ID = IDENT_CURRENT('ImportRequirement')
		END
	SELECT @ID    
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

