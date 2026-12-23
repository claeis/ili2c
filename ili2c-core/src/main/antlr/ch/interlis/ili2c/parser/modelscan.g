header
{
	package ch.interlis.ili2c.parser;
	import ch.interlis.ili2c.modelscan.*;
	import java.util.*;
	import ch.ehi.basics.logging.EhiLogger;
	import ch.interlis.ili2c.metamodel.Ili2cSemanticException;
	import ch.ehi.basics.settings.Settings;
}

class Ili2ModelScan extends Parser;

options
{
  codeGenMakeSwitchThreshold = 3;
  codeGenBitsetTestThreshold = 4;
  buildAST=false;
  //importVocab=Ili2Parser;
}
{
  private IliFile iliFile=null;
  private IliModel model=null;
  static public void mergeFile(IliFile iliFile1,
    java.io.Reader stream
    )
  {
  	mergeFile(iliFile1,new IliScanLexer (stream));
  }
  static public void mergeFile(IliFile iliFile1,
    java.io.InputStream stream
    )
  {
  	mergeFile(iliFile1,new IliScanLexer (stream));
  }
  static public void mergeFile(IliFile iliFile1,
    IliScanLexer lexer
    )
  {
    try{
          // create token objects augmented with links to hidden tokens. 
      lexer.setTokenObjectClass("antlr.CommonHiddenStreamToken");

      // create filter that pulls tokens from the lexer
      antlr.TokenStreamHiddenTokenFilter filter = new antlr.TokenStreamHiddenTokenFilter(lexer);

      // tell the filter which tokens to hide, and which to discard
      filter.hide(ILI_DOC);
      filter.hide(ILI_METAVALUE);

		Ili2ModelScan parser = new Ili2ModelScan(filter);
		parser.iliFile=iliFile1;
		parser.setFilename(iliFile1.getPath());
		  parser.file();
		if(parser.model!=null){
			parser.iliFile.addModel(parser.model);
		}
    }catch(RecognitionException ex){
  		throw new Ili2cSemanticException(ex.getLine(),ex); // not really a semantic exception; but avoid a new ili2c specific RuntimeExcpetion
    }catch(antlr.TokenStreamRecognitionException ex){
    	if(ex.recog instanceof RecognitionException){
	  		throw new Ili2cSemanticException(ex.recog.getLine(),ex); // not really a semantic exception; but avoid a new ili2c specific RuntimeExcpetion
    	}
  		throw new Ili2cSemanticException(ex); // not really a semantic exception; but avoid a new ili2c specific RuntimeExcpetion
     }catch(TokenStreamException ex){
  		throw new Ili2cSemanticException(ex); // not really a semantic exception; but avoid a new ili2c specific RuntimeExcpetion
     }
  }
  static public double getIliVersion(java.io.Reader stream)
  {
  	return getIliVersion(new IliScanLexer (stream));
  }
  static public double getIliVersion(java.io.InputStream stream)
  {
  	return getIliVersion(new IliScanLexer (stream));
  }
  static public double getIliVersion(IliScanLexer lexer
    )
  {
  	try{
		Ili2ModelScan parser = new Ili2ModelScan(lexer);
		double version=parser.version();
		return version;
  	}
  	catch(Exception ex){
		// ignore errors
	}
	return 0.0;
  }
	private String getIliDoc()
	throws antlr.TokenStreamException
	{ 
		String ilidoc=null;
		ArrayList docs=new ArrayList();
		antlr.CommonHiddenStreamToken cmtToken=((antlr.CommonHiddenStreamToken)LT(1)).getHiddenBefore();
		while(cmtToken!=null){
			if(cmtToken.getType()==ILI_DOC){
				docs.add(0,cmtToken);
			}
			cmtToken=cmtToken.getHiddenBefore();
		}
		Iterator doci=docs.iterator();
		StringBuilder buf=new StringBuilder();
		String sep="";
		while(doci.hasNext()){
			cmtToken=(antlr.CommonHiddenStreamToken)doci.next();
			ilidoc=cmtToken.getText().trim();
			if(ilidoc.startsWith("/**")){
				ilidoc=ilidoc.substring(3);
			}
			if(ilidoc.endsWith("*/")){
				ilidoc=ilidoc.substring(0,ilidoc.length()-2);
			}
			java.io.LineNumberReader lines=new java.io.LineNumberReader(new java.io.StringReader(ilidoc.trim()));
			String line;
			try{
				while((line=lines.readLine())!=null){
					line=line.trim();
					if(line.startsWith("*")){
						line=line.substring(1).trim();
					}
					buf.append(sep);
					buf.append(line);
					sep="\n";
				}
			}catch(java.io.IOException ex){
				EhiLogger.logError(ex);
			}
		}
			ilidoc=buf.toString();
			if(ilidoc.length()==0){
				ilidoc=null;
			}
		return ilidoc;
	}
	private ch.ehi.basics.settings.Settings getMetaValues()
	throws antlr.TokenStreamException
	{ 
		ArrayList docs=new ArrayList();
		antlr.CommonHiddenStreamToken cmtToken=((antlr.CommonHiddenStreamToken)LT(1)).getHiddenBefore();
		while(cmtToken!=null){
			if(cmtToken.getType()==ILI_METAVALUE){
				docs.add(0,cmtToken);
			}
			cmtToken=cmtToken.getHiddenBefore();
		}
		Iterator doci=docs.iterator();
		StringBuilder metaValuesText=new StringBuilder();
		String sep="";
		while(doci.hasNext()){
			cmtToken=(antlr.CommonHiddenStreamToken)doci.next();
			String valueText=cmtToken.getText().trim();
			metaValuesText.append(sep+valueText);
			sep=";";
		}
		ch.ehi.basics.settings.Settings metaValues=null;
		try{
			metaValues=MetaValue.parseMetaValues(metaValuesText.toString());
		}catch(antlr.ANTLRException ex){
			reportError(new RecognitionException("failed to parse Metavalue <"+metaValuesText.toString()+">",getFilename(),LT(1).getLine()));
		}
		return metaValues;
	}
}
file 
{double version=0.0;
	  String ilidoc=null;
	  Settings metaValues=null;

}
: (("INTERLIS" v:DEC  {version=Double.parseDouble(v.getText());}    // INTERLIS 2.x
   )
   | ("TRANSFER" NAME SEMI {version=1.0;} // INTERLIS 1
   )
	)
	((
	   (    { ilidoc=getIliDoc(); metaValues=getMetaValues();
		    }
	   		"MODEL" n:NAME (	LPAREN lang:NAME RPAREN )? 
		{
			if(model!=null){
				iliFile.addModel(model);
			}
			model=new IliModel();
			model.setName(n.getText());
			model.setIliVersion(version);
			if(lang!=null){
		          model.setLanguage(lang.getText());
			}
			model.setDocumentation(ilidoc);
			model.setMetaValues(metaValues);
			
			//EhiLogger.debug(iliFile.getFilename().toString() +", "+n.getText());
		}
	   )
	| ( "AT" issuerToken:STRING {
			String issuer=issuerToken.getText();
			model.setIssuer(issuer);
		}
	  )
	| (	"VERSION" ver:STRING (verexpl:EXPLANATION)? {
			model.setModelVersion(ver.getText());
			if(verexpl!=null){
				model.setModelVersionExpl(verexpl.getText());
			}
		}
	  )
	| ("TRANSLATION" "OF" trsl:NAME
		{
			String name=trsl.getText();
			//EhiLogger.debug("  "+name);
			if(model!=null){
				model.addDepenedency(name);
			}
		}
		)
	| ("IMPORTS" ("UNQUALIFIED")? (imp1:NAME
		{
			String name=imp1.getText();
			//EhiLogger.debug("  "+name);
			if(model!=null){
				model.addDepenedency(name);
			}
		}
		|"INTERLIS") 
		(options {
		        warnWhenFollowAmbig=false;
		    }
		: COMMA ("UNQUALIFIED")? (imp2:NAME
		{
			String name=imp2.getText();
			//EhiLogger.debug("  "+name);
			if(model!=null){
				model.addDepenedency(name);
			}
		}
		|"INTERLIS"))*)
	 | .
	 )
	)*
	
;
version 
	returns[double v]
	{
	v=0.0;
	}
: ("INTERLIS" dec:DEC       // INTERLIS 2.x
	{v= Double.parseDouble(dec.getText());}
)
| ("TRANSFER" NAME SEMI // INTERLIS 1
	{v= 1.0;}
)
;


class IliScanLexer extends Lexer;
options {
  charVocabulary = '\u0000'..'\uFFFE'; // set the vocabulary to be all 8 bit binary values
  k=5;                   // number of lookahead characters
  testLiterals = false;  // do not test for literals by default
}


tokens {
  PLUS;
  MINUS;
}

{
  public boolean isIli1=false;
}

// Whitespace -- ignored
WS
  : (
      ' '
    | '\t'
    | '\f'

    // handle newlines
    | (
        options { generateAmbigWarnings=false; } :

        "\r\n"  // DOS
        | '\r'    // Macintosh
        | '\n'    // Unix
      )
      { newline(); }
    )+
    { $setType(Token.SKIP); }
  ;
  
ILI_METAVALUE
  : "!!@"!
    ( ~('\n'|'\r'|'\uFFFF') )*
    ( '\n' | ('\r' ( '\n' )?)|'\uFFFF')
    { newline(); }
  ;

// Single Line comment -- ignored
//  '\uFFFF' == EOF in antlr 2.7.7
SL_COMMENT
  : "!!"!
    ( ~('\n'|'\r'|'\uFFFF') )*
    ( '\n' | ('\r' ( '\n' )?)|'\uFFFF')
    { 
    	$setType(Token.SKIP); newline(); 
    }
  ;

ILI_DOC
{int line=0;int col=0;}
  : "/**" {line=getLine();col=getColumn();}
    ( /* '\r' '\n' can be matched in one alternative or by matching
         '\r' in one iteration and '\n' in another.  I am trying to
         handle any flavor of newline that comes in, but the language
         that allows both "\r\n" and "\r" and "\n" to all be valid
         newline is ambiguous.  Consequently, the resulting grammar
         must be ambiguous.  I'm shutting this warning off.
      */
      options {
        generateAmbigWarnings=false;
      }
      :
      { LA(2) != '/' }? '*'
      | ILI_DOC
      | '\r' '\n'  {newline();}
      | '\r'       {newline();}
      | '\n'       {newline();}
      | '\uFFFF'   {throw new antlr.RecognitionException("Unterminated comment", getFilename(), line, col);}
      | ~('*'|'\n'|'\r')
    )*
    "*/"
  ;
  
/* multiple line comments
 are ignored.
   This code has been copied from the ANTLR example grammar for
   the Java syntax.
*/
ML_COMMENT
{int line=0;int col=0;}
  : "/*" {line=getLine();col=getColumn();}
    ( /* '\r' '\n' can be matched in one alternative or by matching
         '\r' in one iteration and '\n' in another.  I am trying to
         handle any flavor of newline that comes in, but the language
         that allows both "\r\n" and "\r" and "\n" to all be valid
         newline is ambiguous.  Consequently, the resulting grammar
         must be ambiguous.  I'm shutting this warning off.
      */
      options {
        generateAmbigWarnings=false;
      }
      :
      { LA(2) != '/' }? '*'
      | ML_COMMENT
      | '\r' '\n'  {newline();}
      | '\r'       {newline();}
      | '\n'       {newline();}
      | '\uFFFF'   {throw new antlr.RecognitionException("Unterminated comment", getFilename(), line, col);}
      | ~('*'|'\n'|'\r')
    )*
    "*/"
    {$setType(Token.SKIP);}
  ;


// see multiple-line comments in ANTLR example grammar for Java syntax
EXPLANATION
{int line=0;int col=0;}
  : "//"! {line=getLine();col=getColumn();}
    (
      /* '\r' '\n' can be matched in one alternative or by matching
         '\r' in one iteration and '\n' in another.  I am trying to
         handle any flavor of newline that comes in, but the language
         that allows both "\r\n" and "\r" and "\n" to all be valid
         newline is ambiguous.  Consequently, the resulting grammar
         must be ambiguous.  I'm shutting this warning off.
      */
      options { generateAmbigWarnings=false; } :

      { LA(2)!='/' }? '/'
      | '\r' '\n'		{newline();}
      | '\r'			{newline();}
      | '\n'			{newline();}
      | '\uFFFF'   {throw new antlr.RecognitionException("Unterminated explanation", getFilename(), line, col);}
      | ~('/'|'\n'|'\r')
    )*
    "//"!
  ;


LPAREN options { paraphrase = "'('"; }
  : '('
  ;


RPAREN options { paraphrase = "')'"; }
  : ')'
  ;


LBRACE options { paraphrase = "'['"; }
  : '['
  ;


RBRACE options { paraphrase = "']'"; }
  : ']'
  ;


LCURLY options { paraphrase = "'{'"; }
  : '{'
  ;

RCURLY options { paraphrase = "'}'"; }
  : '}'
  ;


STAR options { paraphrase = "'*'"; }
  : '*'
  ;

SLASH options { paraphrase = "'/'"; }
  : '/'
  ;

BACKSLASH options { paraphrase = "'\\'"; }
  : '\\'
  ;


PERCENT options { paraphrase = "'%'"; }
  : '%'
  ;

AT options { paraphrase = "'@'"; }
  : '@'
  ;


HASH options { paraphrase = "'#'"; }
  : '#'
  ;


TILDE options { paraphrase = "'~'"; }
  : '~'
  ;


LESS options { paraphrase = "'<'"; }
  : '<'
  ;

LESSEQUAL options { paraphrase = "'<='"; }
  : "<="
  ;

GREATERGREATER options { paraphrase = "'>>'"; }
  : ">>"
  ;
GREATER options { paraphrase = "'>'"; }
  : '>'
  ;

GREATEREQUAL options { paraphrase = "'>='"; }
  : ">="
  ;


SEMI options { paraphrase = "';'"; }
  : ';'
  ;


EQUALS options { paraphrase = "'='"; }
  : '='
  ;


EQUALSEQUALS options { paraphrase = "'=='"; }
  : "=="
  ;


LESSGREATER options { paraphrase = "'<>'"; }
  : "<>"
  ;


BANGEQUALS options { paraphrase = "'!='"; }
  : "!="
  ;


COLONEQUALS options { paraphrase = "':='"; }
  : ":="
  ;


DOT options { paraphrase = "'.'"; }
  : '.'
  ;


DOTDOT options { paraphrase = "'..'"; }
  : ".."
  ;


COLON options { paraphrase = "':'"; }
  : ':'
  ;


COMMA options { paraphrase = "','"; }
  : ','
  ;


LESSMINUS options { paraphrase = "'<-'"; }
  : "<-"
  ;


POINTSTO options { paraphrase = "'->'"; }
  : "->"
  ;


AGGREGATE options { paraphrase = "'-<>'"; }
  : "-<>"
  ;


ASSOCIATE options { paraphrase = "'--'"; }
	: "--"
	;

COMPOSITE options { paraphrase = "'-<#>'"; }
	: "-<#>"
	;

protected ESC
  : '\\'
    ( '"' | '\\' | 'u' HEXDIGIT HEXDIGIT HEXDIGIT HEXDIGIT )
  ;


STRING
  : '"'!
    ( ESC | ~( '"' | '\\' ) )*
    '"'!
  ;


protected DIGIT
    :   '0' .. '9'
    ;

protected LETTER
    :   'a' .. 'z' | 'A' .. 'Z'
    ;


protected POSINT
  : ( DIGIT )+
  ;


protected NUMBER
  : ( '+'! | '-')? POSINT
  ;


protected ILI1_SCALING
  : 'S'  NUMBER
  ;

protected SCALING
  : ('E'|'e')  NUMBER
  ;

protected ILI1_DEC
  : NUMBER
    ( DOT POSINT )?
    ( ILI1_SCALING )?
  ;

/*
Dec = ( Number [ '.' PosNumber ] | Float ).
Float = [ '+' | '-' ] '0.' (('1'|'2'|...|'9') [PosNumber] | (* '0' *))
        Scaling.
*/

protected DEC
  : 
  (( '+' | '-')? '0' DOT ('1'..'9' POSINT | ('0')+) ('e' | 'E')) => NUMBER DOT POSINT SCALING
  | NUMBER
    ( DOT POSINT )?
     ;      



protected HEXDIGIT
  : DIGIT
    | 'a' .. 'f'
    | 'A' .. 'F'
  ;


HEXNUMBER
  :  '0' ( 'x' | 'X' ) (HEXDIGIT)+
  ;


NUMERICSTUFF
  : ( POSINT DOTDOT ) => POSINT { $setType(POSINT); }
  | ( NUMBER DOTDOT ) => NUMBER { $setType(NUMBER); }
  | ( NUMBER ( '.' | {isIli1}? 'S' | {!isIli1}? ('e' | 'E') ) ) => ({isIli1}? ILI1_DEC { $setType(ILI1_DEC); } | {!isIli1}? DEC { $setType(DEC); })
  | '+'! ( POSINT {$setType(NUMBER);} | {$setType(PLUS);})
  | '-' ( POSINT {$setType(NUMBER);} | {$setType(MINUS);})
  | POSINT {$setType(POSINT);}
  ;


NAME
options { testLiterals = true; }
  :  LETTER
     ( LETTER | '_' | DIGIT )*
  ;
