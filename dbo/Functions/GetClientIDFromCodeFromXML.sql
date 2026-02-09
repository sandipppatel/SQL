CREATE FUNCTION [dbo].[GetClientIDFromCodeFromXML]
(
    @ClientNotation varchar(30)

)
RETURNS int
AS
BEGIN

DECLARE @ClientID INT=0;
	   BEGIN
		 SELECT @ClientID=
			 ( CASE 
		    --WHEN  @ClientNotation='HMK' THEN 178
				WHEN @ClientNotation='FECP' THEN 26
				WHEN @ClientNotation='AZN' THEN 159
				WHEN @ClientNotation='VZT' THEN 147
				WHEN @ClientNotation='VZW' THEN 148
				WHEN @ClientNotation='VZBC' THEN 146
				WHEN @ClientNotation='EZI' THEN 22
				WHEN @ClientNotation='ABL' THEN 190
				WHEN @ClientNotation='ABV' THEN 191
				WHEN @ClientNotation='JNJN' THEN 39
				WHEN @ClientNotation='FNC' THEN 29
				WHEN @ClientNotation='TD' THEN 173
				WHEN @ClientNotation='CRGL' THEN 203
				WHEN @ClientNotation='AMAG' THEN 219
				WHEN @ClientNotation='ABC' THEN 216
				WHEN @ClientNotation='NM' THEN 239
				WHEN @ClientNotation='CELG' THEN 242
				WHEN @ClientNotation='JCI2' THEN 257
				WHEN @ClientNotation='HOLO' THEN 262
				WHEN @ClientNotation='WERK' THEN 263
				WHEN @ClientNotation='RID' THEN 209
				WHEN @ClientNotation='GILD' THEN 225
				WHEN @ClientNotation='MDLZ' THEN 224
				WHEN @ClientNotation='ESI' THEN 22
				WHEN @ClientNotation='SNFI' THEN 115
				WHEN @ClientNotation='PNGH' THEN 255
				WHEN @ClientNotation='ABC' THEN 216
			    WHEN @ClientNotation='BASF' THEN 248
				WHEN @ClientNotation='TCCC' THEN 285
				WHEN @ClientNotation='ROCG' THEN 267

			END)
	   END
    
  
  RETURN @ClientID
	
end

GO

