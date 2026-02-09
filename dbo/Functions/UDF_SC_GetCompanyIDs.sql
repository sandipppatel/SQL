
CREATE FUNCTION [dbo].[UDF_SC_GetCompanyIDs]  
()  
RETURNS varchar(500)  
AS  
BEGIN  
  
Declare @CID varchar(500)  
   
   
Select @CID = Stuff((Select ','+ LTRIM(RTRIM(Str(CompanyID)))  from CompanyMaster Where CompanyName in (  
'SourceAbled Team',  
'Rangam Technologies',  
'Bender Virtual Fair',  
'Autism at Virtual Fair',  
'The Spectrum Careers',  
'Indeed',  
'DisabilityIN - NextGen',  
'LinkedIN') FOR XML PATH('')),1,1,'')  
  
 return @CID  
END

GO

